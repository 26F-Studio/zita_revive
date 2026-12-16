-- Pure Lua 5.1/LuaJIT MessagePack codec; no external modules or I/O.
-- Arrays are nonempty tables whose keys are exactly 1..N; all other tables
-- (including {}) are maps. Strings encode as str; str and bin decode to strings.
-- Integers outside [-9007199254740991, 9007199254740991] are rejected.
local MP_MAX_INTEGER=9007199254740991
local MP_MAX_DEPTH=64
local MP_MAX_NODES=100000
local MP_MAX_STRING=16777216

local function uintBE(n,width)
    if type(width)~="number" or width%1~=0 or width<1 or width>8 then
        error("invalid big-endian integer width", 2)
    end
    if type(n)~="number" or n~=n or n<0 or n>MP_MAX_INTEGER or n%1~=0 then
        error("unsigned integer outside safe range", 2)
    end
    local bytes={}
    for i=width,1,-1 do
        bytes[i]=string.char(n%256)
        n=math.floor(n/256)
    end
    if n~=0 then error("integer does not fit big-endian width", 2) end
    return table.concat(bytes)
end

local function readBE(data,pos,width)
    if type(data)~="string" or type(pos)~="number" or pos%1~=0 or pos<1
        or type(width)~="number" or width%1~=0 or width<1 or width>8 then
        error("invalid big-endian read arguments", 2)
    end
    if pos>#data-width+1 then error("truncated big-endian integer", 2) end
    local n=0
    for i=pos,pos+width-1 do
        local b=string.byte(data, i)
        if n>math.floor((MP_MAX_INTEGER-b)/256) then
            error("unsigned integer outside safe range", 2)
        end
        n=n*256+b
    end
    return n,pos+width
end

local function mpEncode(value,useRecords)
    local parts,active,nodes={},{},0
    local function emit(s) parts[#parts+1]=s end
    local function header(n,fixedBase,fixedMax,code16,code32)
        if n<=fixedMax then
            emit(string.char(fixedBase+n))
        elseif n<=65535 then
            emit(string.char(code16)..uintBE(n, 2))
        else
            emit(string.char(code32)..uintBE(n, 4))
        end
    end
    local encode
    encode=function(v,depth)
        nodes=nodes+1
        if nodes>MP_MAX_NODES then error("MessagePack node limit exceeded") end
        if depth>MP_MAX_DEPTH then error("MessagePack depth limit exceeded") end
        local kind=type(v)
        if kind=="nil" then
            emit(string.char(192))
        elseif kind=="boolean" then
            emit(string.char(v and 195 or 194))
        elseif kind=="number" then
            if v~=v or v<-MP_MAX_INTEGER or v>MP_MAX_INTEGER then
                error("MessagePack encoder requires a finite safe-range number")
            end
            if v%1~=0 then
                local magnitude=math.abs(v)
                local fraction,exponent=math.frexp(magnitude)
                exponent=exponent+1022
                if exponent<=0 then
                    fraction=magnitude/2^-1074; exponent=0
                else
                    fraction=(fraction*2-1)*2^52
                end
                local high=(v<0 and 2147483648 or 0)+exponent*1048576+math.floor(fraction/4294967296)
                emit(string.char(203)..uintBE(high,4)..uintBE(fraction%4294967296,4))
                return
            end
            if v>=0 then
                if v<=(useRecords and 63 or 127) then
                    emit(string.char(v))
                elseif v<=255 then
                    emit(string.char(204)..uintBE(v, 1))
                elseif v<=65535 then
                    emit(string.char(205)..uintBE(v, 2))
                elseif v<=4294967295 then
                    emit(string.char(206)..uintBE(v, 4))
                else
                    emit(string.char(207)..uintBE(v, 8))
                end
            elseif v>=-32 then
                emit(string.char(256+v))
            else
                local width,tag
                if v>=-128 then
                    width,tag=1,208
                elseif v>=-32768 then
                    width,tag=2,209
                elseif v>=-2147483648 then
                    width,tag=4,210
                else
                    width,tag=8,211
                end
                -- Complement abs(v)-1 instead of forming an unsafe 2^64+v.
                local magnitude=uintBE(-v-1, width)
                local bytes={}
                for i=1,width do bytes[i]=string.char(255-string.byte(magnitude, i)) end
                emit(string.char(tag)..table.concat(bytes))
            end
        elseif kind=="string" then
            local n=#v
            if n>MP_MAX_STRING then error("MessagePack string limit exceeded") end
            if n<=31 then
                emit(string.char(160+n))
            elseif n<=255 then
                emit(string.char(217)..uintBE(n, 1))
            elseif n<=65535 then
                emit(string.char(218)..uintBE(n, 2))
            else
                emit(string.char(219)..uintBE(n, 4))
            end
            emit(v)
        elseif kind=="table" then
            if active[v] then error("cyclic MessagePack table") end
            active[v]=true
            local count,maxIndex,isArray=0,0,true
            -- next/rawget deliberately avoid table metamethod execution.
            for k in next,v do
                count=count+1
                if count>MP_MAX_NODES then error("MessagePack node limit exceeded") end
                if type(k)~="number" or k%1~=0 or k<1 or k>MP_MAX_NODES then
                    isArray=false
                elseif k>maxIndex then
                    maxIndex=k
                end
            end
            isArray=isArray and count>0 and maxIndex==count
            if isArray then
                if count>MP_MAX_NODES-nodes then error("MessagePack node limit exceeded") end
                header(count, 144, 15, 220, 221)
                for i=1,count do encode(rawget(v, i), depth+1) end
            else
                if count>math.floor((MP_MAX_NODES-nodes)/2) then
                    error("MessagePack node limit exceeded")
                end
                if useRecords then
                    -- msgpackr默认将普通map解为JS Map；API需要具有username等属性的对象。
                    -- 每个对象就地定义record 0，不依赖服务端持久结构字典。
                    emit(string.char(212,114,64))
                    header(count,144,15,220,221)
                    local keys={}
                    for k in next,v do
                        if type(k)~='string' then error('MessagePack record key must be string') end
                        keys[#keys+1]=k
                        encode(k,depth+1)
                    end
                    for _,k in ipairs(keys) do encode(rawget(v,k),depth+1) end
                else
                    header(count, 128, 15, 222, 223)
                    for k,item in next,v do
                        encode(k, depth+1)
                        encode(item, depth+1)
                    end
                end
            end
            active[v]=nil
        else
            error("unsupported MessagePack value type: "..kind)
        end
    end
    encode(value, 1)
    return table.concat(parts)
end

local function mpDecode(data,pos)
    if type(data)~="string" then error("MessagePack input must be a string", 2) end
    if pos==nil then pos=1 end
    if type(pos)~="number" or pos%1~=0 or pos<1 or pos>#data then
        error("invalid or truncated MessagePack position", 2)
    end
    local nodes=0
    -- TETR.IO实际返回msgpackr扩展：record定义/引用、字符串bundle，而非仅标准MessagePack。
    -- 结构字典限定在单条消息内，不从服务端加载或执行代码。
    local structures,arrayLengths,bundle,bundleStart,postBundle={},{},nil,nil,nil
    local function need(n)
        if n<0 or pos>#data-n+1 then error("truncated MessagePack input") end
    end
    local function unsigned(width)
        local n
        n,pos=readBE(data, pos, width)
        return n
    end
    local function bytes(n)
        if n>MP_MAX_STRING then error("MessagePack string limit exceeded") end
        need(n)
        local s=string.sub(data, pos, pos+n-1)
        pos=pos+n
        return s
    end
    local function signed(width)
        need(width)
        if string.byte(data, pos)<128 then return unsigned(width) end
        local magnitude=0
        for i=pos,pos+width-1 do
            local b=255-string.byte(data, i)
            -- abs(value)-1 must be <= MAX-1 before adding the final one.
            if magnitude>math.floor((MP_MAX_INTEGER-1-b)/256) then
                error("signed integer outside safe range")
            end
            magnitude=magnitude*256+b
        end
        pos=pos+width
        return -(magnitude+1)
    end
    local function floating(width)
        local sign,exponent,fraction,fractionBits,bias,maxExponent
        if width==4 then
            local word=unsigned(4)
            sign=word>=2147483648 and -1 or 1
            exponent=math.floor(word/8388608)%256
            fraction,fractionBits,bias,maxExponent=word%8388608,23,127,255
        else
            local high,low=unsigned(4),unsigned(4)
            sign=high>=2147483648 and -1 or 1
            exponent=math.floor(high/1048576)%2048
            fraction=(high%1048576)*4294967296+low
            fractionBits,bias,maxExponent=52,1023,2047
        end
        if exponent==maxExponent then
            if fraction==0 then return sign*math.huge end
            return 0/0
        end
        if exponent==0 then
            return sign*(fraction*2^(1-bias-fractionBits))
        end
        return sign*((1+fraction/2^fractionBits)*2^(exponent-bias))
    end
    local decode
    local function array(n,depth)
        if n>MP_MAX_NODES-nodes then error("MessagePack node limit exceeded") end
        need(n) -- Every element occupies at least one byte.
        local result={}
        arrayLengths[result]=n
        for i=1,n do result[i]=decode(depth+1) end
        return result
    end
    local function map(n,depth)
        if n>math.floor((MP_MAX_NODES-nodes)/2) then error("MessagePack node limit exceeded") end
        need(n*2)
        local result={}
        for _=1,n do
            local key=decode(depth+1)
            if key==nil or (type(key)=="number" and key~=key) then
                error("MessagePack map key cannot be nil or NaN")
            end
            local value=decode(depth+1)
            result[key]=value
        end
        return result
    end
    local function readRecord(structure,depth)
        local result={}
        for _,key in ipairs(structure.keys) do result[key]=decode(depth+1) end
        return result
    end
    local function bundleString()
        need(1)
        local tag=data:byte(pos); pos=pos+1
        if tag>=160 and tag<=191 then return bytes(tag-160) end
        if tag==217 then return bytes(unsigned(1)) end
        if tag==218 then return bytes(unsigned(2)) end
        if tag==219 then return bytes(unsigned(4)) end
        error('MessagePack bundle requires strings')
    end
    local function bundleSlice(length)
        if not bundle or type(length)~='number' or length%1~=0 or math.abs(length)>MP_MAX_STRING then
            error('MessagePack bundle reference invalid')
        end
        local index=length>0 and 2 or 1
        local text=bundle.strings[index]
        local first,cursor,remaining=bundle.positions[index],bundle.positions[index],math.abs(length)
        -- msgpackr计数单位为JS UTF-16 code unit，不能直接拿它当UTF-8字节数。
        while remaining>0 do
            local b=text:byte(cursor)
            if not b then error('MessagePack bundle string truncated') end
            local width=b<128 and 1 or b>=194 and b<224 and 2 or b<240 and b>=224 and 3 or b>=240 and b<=244 and 4
            if not width or cursor+width-1>#text then error('MessagePack bundle UTF-8 invalid') end
            for j=1,width-1 do
                local continuation=text:byte(cursor+j)
                if continuation<128 or continuation>=192 then error('MessagePack bundle UTF-8 invalid') end
            end
            local second=text:byte(cursor+1)
            if width==3 and (b==224 and second<160 or b==237 and second>=160) or
                width==4 and (b==240 and second<144 or b==244 and second>=144) then
                error('MessagePack bundle UTF-8 invalid')
            end
            local units=width==4 and 2 or 1
            if remaining<units then error('MessagePack bundle splits a surrogate pair') end
            remaining=remaining-units; cursor=cursor+width
        end
        bundle.positions[index]=cursor
        return text:sub(first,cursor-1)
    end
    local function extension(n,depth)
        if n>MP_MAX_STRING then error("MessagePack string limit exceeded") end
        need(n+1)
        local extensionType=signed(1)
        local payloadPos=pos
        local payload=bytes(n)
        if extensionType==0x72 and (n==1 or n==2) then
            local low=payload:byte(1)%64
            local high=n==2 and payload:byte(2) or nil
            local id=high and (low<32 and -(high*32+low) or high*32+low) or low
            local keys=decode(depth+1)
            local keyCount=type(keys)=='table' and arrayLengths[keys]
            if not keyCount then error('MessagePack record keys must be an array') end
            for i=1,keyCount do
                if type(keys[i])~='string' then error('MessagePack record key must be string') end
            end
            local structure={keys=keys,high=high}
            structures[id]=structure
            return readRecord(structure,depth)
        elseif extensionType==0x62 then
            if n<4 then error('MessagePack bundle pointer truncated') end
            local target=payloadPos+readBE(payload,1,4)
            local resume=pos
            if target<resume or target>#data then error('MessagePack bundle pointer invalid') end
            pos=target
            local first,second=bundleString(),bundleString()
            bundle={strings={first,second},positions={1,1}}
            bundleStart=target
            postBundle=pos
            pos=resume
            return decode(depth+1)
        elseif extensionType==0 then
            return nil -- msgpackr undefined
        elseif extensionType==0x65 or extensionType==0x73 or extensionType==0x78 or extensionType==0x69 or extensionType==0x70 then
            error('MessagePack unsupported msgpackr wrapper/reference extension')
        end
        return {type=extensionType,data=payload}
    end
    decode=function(depth)
        nodes=nodes+1
        if nodes>MP_MAX_NODES then error("MessagePack node limit exceeded") end
        if depth>MP_MAX_DEPTH then error("MessagePack depth limit exceeded") end
        need(1)
        local tag=string.byte(data, pos)
        pos=pos+1
        if tag<=127 then
            local structure=tag>=64 and structures[tag%64]
            if structure then
                if structure.high==0 then
                    local high=unsigned(1)
                    local low=tag%64
                    local id=low<32 and -(high*32+low) or high*32+low
                    structure=structures[id]
                    if not structure then error('MessagePack record id undefined') end
                end
                return readRecord(structure,depth)
            end
            return tag
        end
        if tag>=224 then return tag-256 end
        if tag>=160 and tag<=191 then return bytes(tag-160) end
        if tag>=144 and tag<=159 then return array(tag-144, depth) end
        if tag>=128 and tag<=143 then return map(tag-128, depth) end
        if tag==192 then return nil end
        if tag==193 then return bundleSlice(decode(depth+1)) end
        if tag==194 then return false end
        if tag==195 then return true end
        if tag==196 or tag==217 then return bytes(unsigned(1)) end
        if tag==197 or tag==218 then return bytes(unsigned(2)) end
        if tag==198 or tag==219 then return bytes(unsigned(4)) end
        if tag==199 then return extension(unsigned(1),depth) end
        if tag==200 then return extension(unsigned(2),depth) end
        if tag==201 then return extension(unsigned(4),depth) end
        if tag==202 then return floating(4) end
        if tag==203 then return floating(8) end
        if tag>=204 and tag<=207 then return unsigned(2^(tag-204)) end
        if tag>=208 and tag<=211 then return signed(2^(tag-208)) end
        if tag>=212 and tag<=216 then return extension(2^(tag-212),depth) end
        if tag==220 then return array(unsigned(2), depth) end
        if tag==221 then return array(unsigned(4), depth) end
        if tag==222 then return map(unsigned(2), depth) end
        if tag==223 then return map(unsigned(4), depth) end
        error("reserved MessagePack tag 0xc1")
    end
    local value=decode(1)
    if postBundle then
        if pos~=bundleStart then error('MessagePack bundle cursor invalid') end
        pos=postBundle
    end
    return value,pos
end

-- 此段与上方编解码器一起在独立 LÖVE 线程运行，不访问机器人全局对象。
local channel,lease,param,jsonModule=...
local socket=require'socket'
bit=require'bit'
errorf=function(fmt,...) error(string.format(fmt,...),2) end
local JSON=require(jsonModule)
love.filesystem=love.filesystem or require'love.filesystem'
STRING={sArg=function(args,switch) return (args..' '):find(switch..' ',1,true)~=nil end}
TABLE=require((jsonModule:gsub('json$','tableExtend')))
local FILE=require((jsonModule:gsub('json$','fileExtend')))
local ORIGIN='https://tetr.io'
local THEORYPACK='application/vnd.osk.theorypack'
local MAX_FRAME=4*1024*1024
local MAX_HTTP=2*1024*1024
local dropped=0

local function emit(kind,text,typ)
    if kind~='fatal' and kind~='exit' and channel:getCount()>=126 then
        dropped=dropped+1; return
    end
    if dropped>0 then
        channel:push{kind='overflow',count=dropped}
        dropped=0
    end
    channel:push{kind=kind,text=text,type=typ}
end

local function fail(text,fatal,wait)
    error({text=text,fatal=fatal,wait=wait},0)
end

local function validToken(token)
    return type(token)=='string' and #token>0 and #token<=16384 and not token:find('[%s%c]')
end

local function loadCachedToken()
    local ok,data=pcall(FILE.load,'qp_token.txt','-string -savedir')
    if not ok then
        -- 只有明确“文件不存在”才允许首次申请；权限/读取异常不能当作没有缓存。
        if tostring(data):find('FILE.load: File not exist',1,true) then return nil end
        fail('游客令牌缓存读取失败；保留缓存并停止，不会重新申请',true)
    end
    if type(data)~='string' or #data>16386 then fail('游客令牌缓存格式无效；请人工检查',true) end
    local token=data:match('^%s*(.-)%s*$')
    if not validToken(token) then fail('游客令牌缓存为空或格式无效；请人工检查',true) end
    return token
end

local function saveCachedToken(token)
    if not validToken(token) then fail('服务器返回的游客令牌格式无效',true) end
    local previous=loadCachedToken()
    if previous then
        if previous~=token then fail('已存在不同游客的缓存，拒绝自动覆盖',true) end
        return
    end
    -- FILE.save成功不返回true，且内部write结果未检查，所以写入后必须回读核对。
    local ok=pcall(FILE.save,token,'qp_token.txt','-string')
    if not ok then fail('游客令牌缓存写入失败；停止连接，不再申请新游客',true) end
    if loadCachedToken()~=token then fail('游客令牌缓存回读校验失败；停止连接',true) end
end

local function shellQuote(value)
    return "'"..value:gsub("'",[['\'']]).."'"
end

local function alive()
    local file=io.open(lease,'r')
    if not file then return false end
    file:close()
    return true
end

local function checkAlive()
    if not alive() then error({cancel=true},0) end
end

local function readFile(path,limit)
    local f=io.open(path,'rb')
    if not f then return '' end
    local data=f:read(limit) or ''
    f:close()
    return data
end

local function writeFile(path,data)
    local f=assert(io.open(path,'wb'),'无法写入临时文件')
    local ok,err=f:write(data)
    f:close()
    assert(ok,err)
end

local function decodeMP(data,pos)
    local value,nextPos=mpDecode(data,pos)
    assert(nextPos==#data+1,'MessagePack 尾部有多余数据')
    return value
end

local function decodeHTTP(raw,contentType)
    if contentType:find(THEORYPACK,1,true) then
        assert(#raw>=4 and raw:byte(1)==0xd4,'TheoryPack 包头无效')
        local typ=raw:byte(2)
        assert(typ==1 or typ==2,'未知 TheoryPack 状态')
        local value=decodeMP(raw,4)
        if typ==2 then return {success=false,error=value} end
        assert(type(value)=='table','TheoryPack 响应必须是对象')
        return value
    end
    return JSON.decode(raw)
end

local function retryAfter(headers)
    local value
    for line in headers:gmatch('[^\r\n]+') do
        local key,v=line:match('^([^:]+):%s*(.-)%s*$')
        if key and key:lower()=='retry-after' then value=v end
    end
    if not value then return 120 end
    if value:match('^%d+$') then return math.max(120,tonumber(value)) end
    -- HTTP-date 使用 UTC 日历计算，不受机器时区/DST 影响。
    local d,m,y,h,min,s=value:match('^%a+,%s+(%d+)%s+(%a+)%s+(%d+)%s+(%d+):(%d+):(%d+)%s+GMT$')
    local months={Jan=1,Feb=2,Mar=3,Apr=4,May=5,Jun=6,Jul=7,Aug=8,Sep=9,Oct=10,Nov=11,Dec=12}
    d,m,y,h,min,s=tonumber(d),months[m],tonumber(y),tonumber(h),tonumber(min),tonumber(s)
    if not (d and m and y and h and min and s) or y<1970 or y>9999 or d>31 or h>23 or min>59 or s>60 then return 120 end
    local before={0,31,59,90,120,151,181,212,243,273,304,334}
    local function leap(n) return math.floor(n/4)-math.floor(n/100)+math.floor(n/400) end
    local days=365*(y-1970)+leap(y-1)-leap(1969)+before[m]+d-1
    if m>2 and y%4==0 and (y%100~=0 or y%400==0) then days=days+1 end
    return math.max(120,days*86400+h*3600+min*60+s-os.time())
end

local function request(path,token,session,body,preserveCreatedToken)
    checkAlive()
    local files={}
    local pipe
    local function temp(data)
        local name=os.tmpname()
        files[#files+1]=name
        if data then writeFile(name,data) end
        return name
    end
    local ok,res=pcall(function()
        local headers={'Accept: '..THEORYPACK,'Origin: '..ORIGIN,'User-Agent: QP-announcement-listener/1.0'}
        if token then
            assert(not token:find('[%c]'),'游客令牌格式无效')
            headers[#headers+1]='Authorization: Bearer '..token
        end
        if session then headers[#headers+1]='x-session-id: '..session end
        if body~=nil then headers[#headers+1]='Content-Type: '..THEORYPACK end
        local headerFile=temp(table.concat(headers,'\n')..'\n')
        local responseHeaders=temp()
        local errors=temp()
        -- -q 必须是第一个参数，防止用户 .curlrc 改写请求；不跟随重定向，不关闭证书验证。
        local cmd=shellQuote(param.curl)..' -q --silent --show-error --proto =https'..
            ' --connect-timeout 10 --max-time '..param.requestTimeout..
            ' --max-filesize '..MAX_HTTP..
            ' --header '..shellQuote('@'..headerFile)..
            ' --dump-header '..shellQuote(responseHeaders)..
            ' --write-out '..shellQuote('\n__QP_HTTP__%{http_code}\n%{content_type}\n')
        if body~=nil then cmd=cmd..' --data-binary '..shellQuote('@'..temp(mpEncode(body,true))) end
        cmd=cmd..' '..shellQuote(ORIGIN..path)..' 2>'..shellQuote(errors)..
            '; status=$?; printf "\\n__QP_EXIT__%s\\n" "$status"'
        pipe=assert(io.popen(cmd,'r'),'无法启动 curl')
        local raw=pipe:read(MAX_HTTP+65536) or ''
        pipe:close(); pipe=nil
        -- 申请请求可能在用户停止监听后才完成。仍解析并缓存已创建的身份，但不再连接。
        if not preserveCreatedToken then checkAlive() end
        local bodyRaw,status,contentType,exit=raw:match('^(.*)\n__QP_HTTP__(%d%d%d)\n([^\n]*)\n\n__QP_EXIT__(%d+)\n$')
        exit=tonumber(exit or raw:match('\n__QP_EXIT__(%d+)\n$'))
        status=tonumber(status)
        -- 即使错误响应正文读取超时/超长，也必须先尊重已收到的拒绝和限流状态。
        if status==401 or status==403 then fail('HTTP '..status..'：游客访问被拒绝，请人工检查验证要求',true) end
        if status==429 then fail('HTTP 429：请求过于频繁，已停止，请人工处理',true,retryAfter(readFile(responseHeaders,65536))) end
        if exit==126 or exit==127 then fail('curl 不存在或不可执行',true) end
        if exit~=0 then fail('curl 请求失败（退出码 '..tostring(exit)..'）') end
        if not bodyRaw or #bodyRaw>MAX_HTTP then fail('HTTP 响应无效（状态 '..tostring(status)..'）') end
        local decoded,value=pcall(decodeHTTP,bodyRaw,contentType)
        if not decoded or type(value)~='table' then fail('HTTP '..tostring(status)..' 响应解码失败：'..path) end
        if value.error and JSON.encode(value.error):lower():find('captcha',1,true) then
            fail('服务要求验证码，已停止；请人工处理后重载 task',true)
        end
        if status~=200 or value.success==false then
            local rejected=token~=nil and (status==200 or status and status>=400 and status<500)
            fail('API 请求未成功：'..path..'（HTTP '..tostring(status)..'）',rejected)
        end
        return value
    end)
    -- curl 自带总超时；这里的阻塞关闭只发生在工作线程。
    if pipe then pcall(function() pipe:close() end) end
    for _,name in ipairs(files) do os.remove(name) end
    if not ok then error(res,0) end
    return res
end

local function createGuestToken()
    local random=assert(io.open('/dev/urandom','rb'),'无法读取系统随机源')
    local bytes=random:read(22)
    random:close()
    assert(bytes and #bytes==22,'随机源读取失败')
    local sid,name='SESS-','guest-'
    local alphabet='0123456789aiueo_'
    for i=1,16 do sid=sid..bytes:byte(i)%10 end
    for i=17,22 do
        local n=bytes:byte(i)%#alphabet+1; name=name..alphabet:sub(n,n)
    end
    local env=request('/api/server/environment',nil,sid)
    local joined=request('/api/users/anonymousJoin',nil,sid,{username=name,captcha=''},true)
    -- 必须在ribbon请求/授权之前持久化，否则后续断线会遗失已创建的游客。
    saveCachedToken(joined.token)
    emit('status','新游客令牌已通过FILE字符串模式保存（不输出内容）')
    checkAlive()
    return joined.token,env
end

local function acquireGuestToken()
    -- Channel跨模块热重载共享，防止旧HTTP申请尚未结束时新worker再次申请。
    -- 此锁限于同一个LÖVE进程；不要让多个独立进程同时初始化同一个空缓存。
    local guard=love.thread.getChannel('qp_guest_creation')
    local acquired=false
    guard:performAtomic(function()
        if guard:getCount()==0 then
            guard:push(true); acquired=true
        end
    end)
    if not acquired then fail('另一个监听线程正在申请/保存游客；已停止，请等待其完成后重载',true) end
    local ok,token,env=pcall(function()
        local cached=loadCachedToken() -- 获锁后再检查，避免先前读空和旧worker保存交错。
        if cached then return cached end
        return createGuestToken()
    end)
    guard:pop()
    if not ok then error(token,0) end
    return token,env
end

local function guest(token,env)
    checkAlive()
    assert(validToken(token),'缺少有效格式的游客令牌')
    env=env or request('/api/server/environment')
    assert(type(env.signature)=='string' or type(env.signature)=='table','缺少环境签名')
    local ribbon=request('/api/server/ribbon',token)
    local spools=type(ribbon.spools)=='table' and ribbon.spools or {}
    local spool=type(spools.spools)=='table' and spools.spools[1] or nil
    local host=type(spool)=='table' and spool.host or 'tetr.io'
    local endpoint=ribbon.endpoint
    assert(type(host)=='string' and (host:match('^[%w.-]+$') or host:match('^[%w.-]+:%d+$')),'Ribbon 主机无效')
    assert(type(endpoint)=='string' and endpoint:match('^/ribbon/') and not endpoint:find('[%c%s#]'),'Ribbon 入口无效')
    local protocol=spool and spools.token
    assert(protocol==nil or type(protocol)=='string' and not protocol:find('[%c%s]'),'WebSocket 子协议无效')
    return {token=token,signature=env.signature,protocol=protocol,url='wss://'..host..endpoint}
end

local function utf8char(n)
    if not n or n<0 or n>0x10ffff or n>=0xd800 and n<=0xdfff then return '' end
    if n<128 then
        return string.char(n)
    elseif n<2048 then
        return string.char(192+math.floor(n/64),128+n%64)
    elseif n<65536 then
        return string.char(224+math.floor(n/4096),128+math.floor(n/64)%64,128+n%64)
    else
        return string.char(240+math.floor(n/262144),128+math.floor(n/4096)%64,128+math.floor(n/64)%64,128+n%64)
    end
end

local entities={amp='&',lt='<',gt='>',quot='"',apos="'",nbsp=' '}
local function decodeEntity(key)
    if entities[key] then return entities[key] end
    if key:sub(1,2):lower()=='#x' then return utf8char(tonumber(key:sub(3),16)) end
    if key:sub(1,1)=='#' then return utf8char(tonumber(key:sub(2))) end
    return '&'..key..';'
end

local function plain(text)
    text=text:gsub('<[bB][rR]%s*/?>','\n'):gsub('<[^>]*>','')
    text=text:gsub('&(#?[%w]+);',decodeEntity):gsub('\194\160',' '):gsub('[%z\1-\8\11-\31\127]',''):match('^%s*(.-)%s*$')
    local n=math.min(#text,4000)
    while n>0 and text:byte(n+1) and text:byte(n+1)>=128 and text:byte(n+1)<192 do n=n-1 end
    return text:sub(1,n)
end

local vipPC={} -- VIP's play count
for _,user in next,param.viplist do vipPC[user:upper()]=0 end
local loginTrack={} -- tracked player's playtime
for _,user in next,param.loginTrack or {} do
    if type(user)=='string' and not user:find('[/\\%c]') then loginTrack[user:upper()]=user end
end
local spokesman={} -- important user chat
for _,user in next,param.spokesman do spokesman[user:upper()]=true end

local trackStates={}
local trackSaveAt=socket.gettime()+600

local function trackLoad(user)
    local path='qp2notify/track_'..user..'.luaon'
    if not FILE.exist(path) then return {} end
    local ok,data=pcall(FILE.load,path,'-luaon')
    if not ok then
        emit('status','QP游玩时间档案读取失败：'..path..'：'..tostring(data))
        return {}
    end
    if type(data)~='table' then
        emit('status','QP游玩时间档案格式无效：'..path)
        return {}
    end
    local segments={}
    for i=1,#data do
        local pair=data[i]
        if type(pair)=='table' and type(pair[1])=='number'
            and (pair[2]==nil or type(pair[2])=='number') then
            segments[#segments+1]={pair[1],pair[2]}
        end
    end
    return segments
end

local function trackGet(user)
    local state=trackStates[user]
    if not state then
        local segments=trackLoad(user)
        local last=segments[#segments]
        local lastEnd=last and last[2] or nil
        state={segments=segments,active=nil,lastEnd=lastEnd,dirty=false}
        trackStates[user]=state
    end
    return state
end

local function trackStart(user)
    local state=trackGet(user)
    if state.active then return end
    local now=os.time()
    if state.lastEnd and now-state.lastEnd<=600 and #state.segments>0 then
        local pair=state.segments[#state.segments]
        pair[2]=nil
        state.active=pair
        state.lastEnd=nil
    else
        local pair={now}
        state.segments[#state.segments+1]=pair
        state.active=pair
    end
    state.dirty=true
end

local function trackStop(user)
    local state=trackStates[user]
    if not state or not state.active then return end
    local now=os.time()
    state.active[2]=now
    state.lastEnd=now
    state.active=nil
    state.dirty=true
end

local function trackInterrupt()
    for _,state in pairs(trackStates) do
        if state.active then
            state.active[2]=nil
            state.active=nil
            state.lastEnd=nil
            state.dirty=true
        end
    end
end

local function trackSaveDirty()
    if not next(trackStates) then return end
    for user,state in pairs(trackStates) do
        if state.dirty then
            FILE.createDirectory('qp2notify')
            local path='qp2notify/track_'..user..'.luaon'
            local ok,err=pcall(FILE.save,state.segments,path,'-luaon')
            if ok then
                state.dirty=false
            else
                emit('status','QP游玩时间档案保存失败：'..path..'：'..tostring(err))
            end
        end
    end
end

local function trackTick()
    if socket.gettime()>=trackSaveAt then
        trackSaveDirty()
        trackSaveAt=socket.gettime()+600
    end
end

-- 消息业务接口，生成“有效数据”包，文案生成由主线程处理
---@return table? #只保证有type属性
local function analyzeMessage(eventID,data)
    if type(data)~='table' then return end
    local username=data.user and (data.user.username or "神秘人"):upper() or "神秘人"
    if eventID==63 then
        username=data.player.options.username:upper()
        local tracked=loginTrack[username]
        if tracked then
            trackStart(tracked)
        end
        if not vipPC[username] then return end
        vipPC[username]=vipPC[username]+1
        if vipPC[username]==3 then
            return {
                type='vip',
                user=username,
            }
        end
    elseif eventID==149 then
        if data.game_embed then
            -- 成绩卡片
            return {
                type='share',
                user=username,
                mods=data.game_embed.mods,
                floor=data.game_embed.floor,
                alt=data.game_embed.altitude,
            }
        end
        if not data.content or data.content=='' then return end
        local text=plain(data.content)
        local lower=text:lower()
        if data.banner and lower:find('world record!') then
            -- 世界纪录
            text=text:gsub('%*','')
            local parts=text:gmatch('%[c%](.-)%[/c%]')
            return {
                type='wr',
                user=text:match('user:([^%)]+)'),
                mode=parts(),
                [lower:find('obtained') and 'new' or 'cur']=parts(),
                old=parts(),
            }
        end
        if data.system then
            -- 系统消息？
            -- if lower:find("joined") then
            --     -- 加入房间（暂不处理）
            --     if not vipPC[username] then return end
            --     vipPC[username]=0
            -- end
            if lower:find("exited") or lower:find("yanked") or lower:find("left") or lower:find("disconnect") then
                -- 离开房间
                local tracked=loginTrack[username]
                if tracked then
                    trackStop(tracked)
                end
                if (vipPC[username] or 0)==0 then return end
                local pc=vipPC[username]
                vipPC[username]=0
                if pc>=3 then
                    return {
                        type='vip',
                        user=username,
                        pc=pc,
                    }
                end
            end
        else
            -- 聊天消息？
            if spokesman[username] then
                return {
                    type='chat',
                    user=username,
                    text=text,
                }
            end
        end
    elseif eventID==153 then
        -- 送礼
        return {
            type='gift',
            user=data.sender:upper(),
            target=data.gift.target:upper(),
        }
    end
    -- 其他（未知）
    -- return {
    --     type='unk',
    --     data=JSON.encode(data),
    -- }
end

-- supervisor 只管理自己创建的子进程。独立连接标记用于重连清理；主租约用于宿主异常退出。
-- websocat 的 stdout 不承载业务数据，唯一输出是退出码；stderr 不回传群聊/日志中的令牌。
local function bridgeCommand(g,port,marker,errors)
    local cmd=shellQuote(param.websocat)..' --oneshot -E -b -S --no-line'..
        ' -B '..(MAX_FRAME+1)..' --max-ws-frame-length '..MAX_FRAME..' --max-ws-message-length '..MAX_FRAME..
        ' --origin '..shellQuote(ORIGIN)
    if g.protocol then cmd=cmd..' --protocol '..shellQuote(g.protocol) end
    cmd=cmd..' '..shellQuote('lengthprefixed:tcp:127.0.0.1:'..port)..' '..shellQuote(g.url)
    return cmd..' >/dev/null 2>'..shellQuote(errors)..' & child=$!; '..
        '(while [ -f '..shellQuote(marker)..' ]; do '..
        'modified=$(stat -c %Y '..shellQuote(lease)..' 2>/dev/null) || break; '..
        'now=$(date +%s) || break; [ "$((now-modified))" -lt 30 ] || break; '..
        'kill -0 "$child" 2>/dev/null || exit 0; sleep 1; done; '..
        'kill -TERM "$child" 2>/dev/null; sleep 2; kill -KILL "$child" 2>/dev/null) & guard=$!; '..
        'wait "$child"; status=$?; kill "$guard" 2>/dev/null; wait "$guard" 2>/dev/null; '..
        'printf "%s\\n" "$status"'
end

local function migrationTarget(g,value)
    local endpoint,host,protocol
    if type(value)=='string' then
        endpoint=value
    elseif type(value)=='table' then
        endpoint=value.endpoint or value.url
        host=value.host
        protocol=value.protocol
        if type(value.spools)=='table' then
            local list=value.spools.spools
            local spool=type(list)=='table' and list[1]
            if type(spool)=='table' then host=spool.host or host end
            protocol=value.spools.token or protocol
        end
    end
    if type(endpoint)~='string' then fail('迁移消息缺少可识别的 endpoint/url',true) end
    local oldHost=g.url:match('^wss://([^/]+)/')
    if endpoint:match('^wss://') then
        host,endpoint=endpoint:match('^wss://([^/]+)(/.*)$')
    end
    host=host or oldHost
    if type(host)~='string' or not (host:match('^[%w.-]+$') or host:match('^[%w.-]+:%d+$')) then fail('迁移主机格式无效',true) end
    local domain=host:lower():gsub(':%d+$','')
    local original=oldHost:lower():gsub(':%d+$','')
    if domain~=original and domain~='tetr.io' and not domain:match('%.tetr%.io$') then
        fail('迁移目标不属于原游戏主机或 tetr.io 域名，已停止',true)
    end
    if type(endpoint)~='string' or not endpoint:match('^/ribbon/') or endpoint:find('[%c%s#]') then fail('迁移入口格式无效',true) end
    protocol=protocol or g.protocol
    if protocol~=nil and (type(protocol)~='string' or protocol:find('[%c%s]')) then fail('迁移子协议无效',true) end
    return {token=g.token,signature=g.signature,protocol=protocol,url='wss://'..host..endpoint}
end

local function listen(g)
    local listener,conn,pipe,marker,errors
    local joined,joinedAt=false,nil
    local ok,result=pcall(function()
        checkAlive()
        listener=assert(socket.bind('127.0.0.1',0),'无法监听本机桥接端口')
        listener:settimeout(.1)
        local _,port=listener:getsockname()
        marker=os.tmpname(); writeFile(marker,'active\n')
        errors=os.tmpname()
        pipe=assert(io.popen(bridgeCommand(g,port,marker,errors),'r'),'无法启动 websocat')
        local started=socket.gettime()
        repeat
            checkAlive()
            conn=listener:accept()
            if socket.gettime()-started>20 then fail('websocat 本机连接超时') end
        until conn
        listener:close(); listener=nil
        conn:settimeout(.1)
        local seq,received,lastPacket=0,0,socket.gettime()
        local sessionReady,lastPing=false,socket.gettime()
        local sendRaw
        local function checkTimeout()
            checkAlive()
            trackTick()
            local now=socket.gettime()
            if now-lastPacket>45 or not joined and now-started>30 then fail('Ribbon 心跳/入房超时') end
            -- Ribbon ping由客户端定时发起，服务器同类型消息是ACK，不应再回显。
            -- WebSocket协议层ping/pong由websocat处理，不能代替此业务层心跳。
            if sessionReady and now-lastPing>=5 then
                lastPing=now
                sendRaw(string.char(9)..uintBE(received,4))
            end
        end
        sendRaw=function(data)
            assert(#data>0 and #data<=MAX_FRAME,'出站消息长度无效')
            data=uintBE(#data,4)..data
            local pos,deadline=1,socket.gettime()+10
            while pos<=#data do
                checkAlive()
                local sent,err,last=conn:send(data,pos)
                pos=(sent or last or pos-1)+1 -- LuaSocket 返回的是原字符串的最后发送位置。
                if err and err~='timeout' then fail('本机桥接发送失败') end
                if socket.gettime()>deadline then fail('本机桥接发送超时') end
            end
        end
        local function send(event,data)
            seq=(seq+1)%0x1000000
            sendRaw(string.char(0xab)..uintBE(seq,3)..string.char(event)..mpEncode(data,true))
        end
        local function readExact(n)
            local chunks,total={},0
            while total<n do
                checkTimeout()
                local data,err,partial=conn:receive(n-total)
                local part=data or partial
                if part and #part>0 then
                    chunks[#chunks+1]=part; total=total+#part
                end
                if err and err~='timeout' then fail('本机桥接已断开或收到截断消息') end
            end
            return table.concat(chunks)
        end
        local packetCount
        local function receivePacket(data,depth)
            packetCount=packetCount+1
            assert(#data>0 and depth<=16 and packetCount<=4096,'Ribbon 包结构过深或过多')
            local typ,pos=data:byte(1),2
            if typ>=128 then
                received=readBE(data,2,3); typ=typ%64; pos=5
            end
            if typ==44 then
                assert(#data>=pos,'空 Ribbon session')
                sessionReady=true; lastPing=socket.gettime()
                send(210,{token=g.token,signature=g.signature,handling={arr=2,das=10,dcd=2,sdf=6,safelock=true,cancel=false,may20g=true,irs='tap',ihs='tap'}})
            elseif typ==9 then
                readBE(data,pos,4) -- 服务端确认已收到的客户端序号；本监听器不做断点重放。
            elseif typ==7 then
                while pos<=#data do
                    local length=readBE(data,pos,4); pos=pos+4
                    assert(length>0 and pos+length-1<=#data,'Ribbon 批次长度无效')
                    receivePacket(data:sub(pos,pos+length-1),depth+1)
                    pos=pos+length
                end
            elseif typ==43 then
                local event=data:byte(pos)
                assert(event,'缺少 Ribbon 事件号')
                local value=decodeMP(data,pos+1)
                if event==210 then
                    if type(value)~='table' or not value.success then fail('Ribbon 游客授权失败',true) end
                    send(129,param.room)
                elseif event==129 then
                    if type(value)~='table' or type(value.id)~='string' or value.id:upper()~=param.room:upper() then
                        fail('无法加入指定公开房间',true)
                    end
                    joined=true; joinedAt=socket.gettime()
                    emit('status','已加入公开房间 '..param.room)
                elseif event==211 then
                    if value==nil then fail('迁移消息为空',true) end
                    error({text='服务器要求迁移',migrate=value},0)
                elseif joined then
                    local message=analyzeMessage(event,value)
                    if message then
                        emit('message',message)
                    end
                end
            elseif typ==4 or typ==19 then
                fail('Ribbon 踢出或拒绝游客会话',true)
            end
        end
        sendRaw(string.char(25))
        while alive() do
            local length=readBE(readExact(4),1,4)
            assert(length>0 and length<=MAX_FRAME,'本机桥接消息长度超出上限')
            local data=readExact(length)
            lastPacket=socket.gettime()
            packetCount=0
            receivePacket(data,0)
        end
    end)
    if conn then conn:close() end
    if listener then listener:close() end
    if marker then os.remove(marker) end -- 必须在 pclose 之前撤销，守护脚本终止 websocat。
    local exit
    if pipe then
        local readOK,status=pcall(function() return pipe:read('*l') end)
        if readOK then exit=tonumber(status) end
        pcall(function() pipe:close() end)
    end
    local diagnostic=errors and readFile(errors,8192):lower() or ''
    if errors then os.remove(errors) end
    if not alive() then return end
    if exit==126 or exit==127 then fail('websocat 不存在或不可执行',true) end
    if diagnostic:find('found argument',1,true) or diagnostic:find('unexpected argument',1,true) or diagnostic:find('unknown option',1,true) then
        fail('websocat 参数不兼容，请使用支持 TLS 的 v1.x（1.13+）版本',true)
    end
    -- 仅提取明确的HTTP状态，不能把URL/子协议中碰巧出现的数字当成拒绝访问。
    local httpStatus=tonumber(diagnostic:match('status[^%d\r\n]*(%d%d%d)%f[%D]') or diagnostic:match('http/%d%.%d%s+(%d%d%d)%f[%D]'))
    if httpStatus==403 or httpStatus==401 then fail('WSS 握手被拒绝，请人工检查验证要求',true) end
    if httpStatus==429 then fail('WSS 握手被限流，已停止，请人工处理',true,120) end
    if not ok then
        if type(result)~='table' then result={text='协议或本机桥接数据解析失败'} end
        result.stable=joinedAt and socket.gettime()-joinedAt>60
        error(result,0)
    end
end

local function main()
    local token=loadCachedToken()
    -- 提前检查命令，避免缺依赖时不断创建游客。路径作为一个 shell 参数引用。
    local check=''
    for _,tool in ipairs{param.curl,param.websocat,'stat','date','sleep'} do
        check=check..'command -v '..shellQuote(tool)..' >/dev/null 2>&1 && '
    end
    local p=assert(io.popen(check..'printf ready','r'),'无法检查命令行依赖')
    local ready=p:read('*a'); p:close()
    if ready~='ready' then fail('缺少 curl/websocat 或 Linux 基础工具 stat、date、sleep',true) end
    local initialEnv
    if token then
        emit('status','已读取游客令牌缓存；连接失败不会自动更换游客')
    else
        -- 在重连循环之外执行，失败（含响应丢失）也不自动再申请。
        token,initialEnv=acquireGuestToken()
    end
    local delay=3
    while alive() do
        local ok,err=pcall(function()
            local env=initialEnv
            initialEnv=nil
            local g=guest(token,env)
            local migrations=0
            while alive() do
                local connected,result=pcall(listen,g)
                if connected then return end
                if type(result)~='table' or result.migrate==nil then
                    trackInterrupt()
                    error(result,0)
                end
                -- 生产连接稳定运行后重置预算；防迁移死循环，不限制长期服务总迁移次数。
                if result.stable then migrations=0 end
                if migrations>=3 then fail('连续迁移次数超出上限',true) end
                migrations=migrations+1
                checkAlive()
                g=migrationTarget(g,result.migrate)
            end
        end)
        if not alive() then return end
        if ok then return end
        if type(err)~='table' then err={text='协议或本地资源处理失败'} end
        if err.cancel then return end
        if err.fatal then
            emit('fatal',err.text); return
        end
        if err.stable then delay=3 end
        local wait=math.max(delay,err.wait or 0)
        emit('status',(err.text or '连接中断')..'；约 '..math.ceil(wait)..' 秒后重试')
        local deadline=socket.gettime()+wait+math.random()
        while alive() and socket.gettime()<deadline do
            trackTick()
            socket.sleep(.2)
        end
        delay=math.min(delay*2,120)
    end
end

local ok,err=pcall(main)
if not ok and alive() then emit('fatal',type(err)=='table' and err.text or '监听线程启动失败，请检查 LuaSocket 和外部命令依赖') end
trackInterrupt()
trackSaveDirty()
os.remove(lease)
emit('exit','监听线程已退出；处理问题后请重载 task')
