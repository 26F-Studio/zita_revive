--[=[ TETR.IO Quick Play 公告播报
    外部依赖：可通过命令行使用的 curl、websocat、Linux 基础工具 stat/date/sleep。

    -- 配置项：见下方的 -- CONFIG 段落

    原理：
    init 启动常驻 TASK 循环；所有群共享一个 Lua 工作线程和游客连接，不消费群消息。
    HTTPS：工作线程 io.popen(curl)；WSS：io.popen 启动 websocat，由它处理 TLS/WebSocket。
    Lua 监听 127.0.0.1 随机端口，websocat 主动连入：
      Lua <-> [4字节大端长度 + Ribbon二进制内容] TCP <-> websocat <-> WSS服务器
    TCP长度头仅用于本机桥接，不传给游戏服务器。协议/MessagePack/公告筛选全部在 Lua 中。
    卸载/热重载删除租约；websocat 通常3秒内终止，curl最多等待requestTimeout秒；主线程不等待。
    宿主异常退出后，独立shell守护在租约30秒过期后终止websocat（再给TERM两秒宽限）。
    硬崩溃可能遗留系统临时文件；正常退出会清理，含令牌的请求头使用os.tmpname私有文件。
    按QQ群号配置播报类型；未单独配置的群使用公共配置，默认配置仅开启worldRecord。
    已单独配置的群省略的开关为false；全部关闭的群不启动监听。
    公告每群限速、最多100条/5分钟，非gift同类型正文60秒内去重；单轮至少2条gift才播报，冷却10秒。
    断线保留游客令牌，重启从缓存恢复；签名/入口每次连接刷新，不缓存。
    缓存异常、验证码、拒绝或限流时停机，保留令牌，不自动清空或换游客；首次申请失败不自动再申请。
    令牌缓存是明文，权限由框架保存目录/系统umask决定，缓存文件名为qp_token.txt。
    lengthprefixed 语义核对：https://github.com/vi/websocat/blob/v1.13.0/src/lengthprefixed_peer.rs
    msgpackr扩展语义：https://github.com/kriszyp/msgpackr/blob/master/unpack.js
]=]

local task
local groupSet={}
local worker
local seen={}

--------------------------------------------------------------
-- CONFIG
local param=Config.extraData.qp2notify or {}
-- 配置方法：在配置文件的extraData内增加 qp2notify={...}，内容格式如下：
TABLE.updateMissing(param,{
    curl='curl', -- 单个可执行文件名或绝对路径，不是 shell 命令
    websocat='websocat',
    requestTimeout=26, -- 单次HTTP请求总超时，1~120秒整数
    room='X-QP', -- 监听的公开房间；所有订阅群共享
    sendInterval=2, -- 每群最短发送间隔，1~3600秒
    filter_default={ -- 默认配置
        wr=true, -- 世界纪录
        gift=false, -- 赠送会员
        share=false, -- 成绩分享
        chat=false, -- 聊天消息
        vip=false, -- 重要玩家加入/离开房间，在下方 viplist 中配置
    },
    filter={
        -- QQ群号；没写的项都按false处理。
        -- [111111]={wr=true,gift=true},
        -- [222222]={...},
    },
    viplist={}, -- 重要玩家名单
})
--------------------------------------------------------------

local function refreshLease(path,create)
    local file=io.open(path,create and 'w' or 'r+')
    if not file and not create then return end
    assert(file,'无法写入 QP 监听租约')
    local ok,err=file:write('qp2notify\n')
    file:close()
    assert(ok,err)
end

local function startWorker()
    local lease=os.tmpname()
    local ok,res=pcall(function()
        refreshLease(lease,true)
        local thread=love.thread.newThread('task/qp2notify_thread.lua')
        local channel=love.thread.newChannel()
        thread:start(channel,lease,param,ZENITHA.path..'json')
        return {thread=thread,channel=channel,lease=lease,lastRefresh=Time()}
    end)
    if not ok then
        os.remove(lease)
        error(res)
    end
    return res
end

local function stopWorker()
    if worker then
        os.remove(worker.lease)
        worker=nil
    end
end

local modMap={
    expert='EX',
    nohold='NH',
    messy='MS',
    gravity='GV',
    volatile='VL',
    doublehole='DH',
    invisible='IN',
    allspin='AS',
    duo='2P',

    snowball='SB',
    pento='PN',
}
local joinText={
    "游戏中",
    "开播了",
    "上号了",
    "开刷了",
}
local leaveText={
    "离开了(%d局)",
    "下播了(%d局)",
    "下线了(%d局)",
    "玩累了(%d局)",
}

local function formatEvent(event)
    if type(event)~='table' then return end
    local typ=event.type
    if typ=='wr' then
        return typ,event.cur and
            ("逼近世界纪录！\n%s 正在挑战 %s\n当前 %s，WR %s"):format(event.user,event.mode,event.cur,event.old) or
            ("%s 打破了 %s 纪录！\n新WR %s，旧WR %s"):format(event.user,event.mode,event.new,event.old)
    elseif typ=='gift' then
        return typ,"有人在批量送会员"
    elseif typ=='chat' then
        return typ,event.user.."说："..event.text
    elseif typ=='share' then
        local text=event.user.." 分享成绩\n"..MATH.roundUnit(event.alt,.1).."m F"..event.floor
        if event.mods[1] then
            TABLE.reverse(event.mods)
            for i=1,#event.mods do
                local str=event.mods[i]
                local cnt
                str,cnt=str:gsub("_reversed","")
                str=modMap[str] or str:upper()
                if cnt>0 then str="r"..str end
                event.mods[i]=str
            end
            text=text.." ["..table.concat(event.mods," ").."]"
        end
        return typ,text
    elseif typ=='vip' then
        if not TASK.lock((event.pc and 'qp2notify_join_' or 'qp2notify_leave_')..event.user,626) then return end
        return typ,event.user.." "..TABLE.getRandom(event.pc and joinText or leaveText):format(event.pc)
    else
        return 'unk',JSON.encode(event.data)
    end
end

local function enqueue(event)
    local typ,content=formatEvent(event)
    if not content or #content>16000 then return end
    local now=Time()
    if typ~='gift' then
        local key=typ..'\n'..content
        if seen[key] and now-seen[key]<60 then return end
        local count=0
        for k,t in pairs(seen) do
            if now-t>=60 then seen[k]=nil else count=count+1 end
        end
        if count>=256 then seen={} end
        seen[key]=now
    end
    local text="[QP2] "..content
    for uid,D in pairs(groupSet) do
        local S=SessionMap[uid]
        if S and not S.priv and S.data.qp2notify==D then
            if (param.filter[S.id] or param.filter_default)[typ] then
                if #D.queue>=100 then
                    table.remove(D.queue,1)
                    if S:lock('qp_queue_full',60) then LOG('warn',uid..' QP播报队列已满，丢弃最旧公告') end
                end
                D.queue[#D.queue+1]={text=text,time=now,type=typ}
            end
        end
    end
end

local function updateWorker()
    if not worker then return end
    local giftCount=0
    for _=1,32 do
        local item=worker.channel:pop()
        if not item then break end
        if item.kind=='message' then
            if type(item.text)=='table' and item.text.type=='gift' then
                giftCount=giftCount+1
            else
                enqueue(item.text)
            end
        elseif item.kind=='fatal' then
            LOG('warn','QP播报停止：'..tostring(item.text))
        elseif item.kind=='status' then
            LOG('info','QP播报：'..tostring(item.text))
        elseif item.kind=='overflow' then
            LOG('warn','QP监听通道过载，丢弃 '..item.count..' 条记录')
        elseif item.kind=='exit' then
            LOG('warn','QP播报：'..item.text)
            stopWorker()
            break
        end
    end
    if giftCount>=2 and TASK.lock('qp2notify_gift',10) then enqueue{type='gift'} end
    if not worker then return end
    if not worker.thread:isRunning() and worker.channel:getCount()==0 then
        LOG('warn','QP监听线程已停止：'..tostring(worker.thread:getError() or '进程退出'))
        stopWorker()
    elseif Time()-worker.lastRefresh>=5 then
        refreshLease(worker.lease)
        worker.lastRefresh=Time()
    end
end

local function updateGroups()
    local now=Time()
    for uid,D in pairs(groupSet) do
        local S=SessionMap[uid]
        local filter=S and param.filter[S.id]
        if not S or S.priv or S.data.qp2notify~=D or not filter then
            groupSet[uid]=nil
        else
            while D.queue[1] and (now-D.queue[1].time>300 or (filter or param.filter_default)[D.queue[1].type]~=true) do table.remove(D.queue,1) end
            if Bot.state=='running' and D.queue[1] and now-D.lastSend>=param.sendInterval then
                local item=table.remove(D.queue,1)
                D.lastSend=now
                local ok,err=pcall(S.send,S,item.text)
                if not ok then LOG('warn',uid..' QP播报发送失败：'..tostring(err)) end
            end
        end
    end
end

local online=false
local function mainLoop()
    -- init 时 Session.new 可能尚未将会话放入 SessionMap，必须先 yield。
    TASK.yieldT(.26)
    while package.loaded['task.qp2notify']==task do
        local ok,err=pcall(function()
            updateGroups()
            if next(groupSet) then updateWorker() end
        end)
        if not ok then
            LOG('warn','QP播报主循环停止：'..tostring(err))
            break
        end
        if not next(groupSet) then break end
        TASK.yieldT(.26)
    end
    stopWorker()
    online=false
end

---@type Task_raw
task={
    init=function(S,D)
        if S.priv or not param.filter[S.id] then return end
        D.queue={}
        D.lastSend=-1e99
        groupSet[S.uid]=D
        if not online then
            local ok,res=pcall(startWorker)
            if not ok then
                LOG('warn',"QP播报启动失败："..tostring(res))
                groupSet[S.uid]=nil
                return
            end
            worker=res
            online=true
            TASK.new(mainLoop)
        end
    end,
}
return task
