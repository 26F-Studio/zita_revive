local map={}
if Config.extraData.ignoreList then
    for i=1,#Config.extraData.ignoreList do
        map[Config.extraData.ignoreList[i]]=true
    end
    LOG('info',"ignore: "..TABLE.getSize(Config.extraData.ignoreList).." IDs will be ignored")
else
    LOG('warn',"ignore: No ignore map configured")
end

---@type Task_raw
return {
    message=function(_,M)
        return map[M.user_id]
    end,
}
