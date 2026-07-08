-------------------------------------------- 申请合服全局函数 --------------------------------------------
function getMergeServerState(withOutOfficer)
    local officer = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil and playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end
    MyPrint("MergeServerManager:getMergeServerState officer is "..tostring(officer))
    local now = LuaController:call("getTimeStamp")
    MyPrint("MergeServerManager:getMergeServerState now is "..tostring(now))
    if MergeServerManager.m_lastMergeTime == nil then -- 上次合服时间
        MergeServerManager.m_lastMergeTime = -1
    end
    if MergeServerManager.m_mergeBreak == nil then -- 合服间隔 天
        MergeServerManager.m_mergeBreak = 0
    end    
    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "merge_open_server") and atoi(MergeServerManager.m_lastMergeTime) + atoi(MergeServerManager.m_mergeBreak) * 24 * 3600 < now then
        if withOutOfficer or officer == 216000 then
            return true
        else
            return false
        end
    else
        return false
    end
end
-------------------------------------------- 申请合服全局函数 --------------------------------------------
MergeServerManager = MergeServerManager or {}
MergeRequestState = {
    NotRequest = 0, -- 未申请
    Requesting = 1, -- 申请中
    RequestMatched = 2, -- 申请匹配成功
}
-------------------------------------------- 获取合服数据协议 --------------------------------------------
local MERGESERVER_GET_COMMAND = "mergeserver.info"
local MergeServerGetCommand = class("MergeServerGetCommand", LuaCommandBase)

function MergeServerGetCommand.create(serverId)
    local ret = MergeServerGetCommand.new()
    ret:initWithName(MERGESERVER_GET_COMMAND)
    return ret
end

function MergeServerGetCommand:handleReceive(dict)
	MyPrint("MergeServerGetCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MERGESERVER_GET_COMMAND then
    	MyPrint("MergeServerGetCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MergeServerGetCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MergeServerGetCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    MergeServerManager.refreshData(params)
    CCSafeNotificationCenter:call("postNotification", "mergeserver_refresh_view", params)
    return true
end
-------------------------------------------- 获取合服数据协议 --------------------------------------------

---------------------------------------------- 申请合服协议 ---------------------------------------------
local MERGESERVER_REQUEST_COMMAND = "mergeserver.apply"
local MergeServerRequestCommand = class("MergeServerRequestCommand", LuaCommandBase)

function MergeServerRequestCommand.create(serverId, reason)
    local ret = MergeServerRequestCommand.new()
    ret:putParam("dstServer", CCString:create(serverId))
    ret:putParam("mergeReason", CCString:create(reason))
    ret:initWithName(MERGESERVER_REQUEST_COMMAND)
    return ret
end

function MergeServerRequestCommand:handleReceive(dict)
    MyPrint("MergeServerRequestCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MERGESERVER_REQUEST_COMMAND then
        MyPrint("MergeServerRequestCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MergeServerRequestCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MergeServerRequestCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    MergeServerManager.refreshData(params)
    CCSafeNotificationCenter:call("postNotification", "mergeserver_refresh_view", params)
    return true
end
---------------------------------------------- 申请合服协议 ---------------------------------------------

function MergeServerManager.initData(params, dataConfig)
    MyPrint("MergeServerManager.initData", params)
    
    if MergeServerManager.m_lastMergeTime == nil then -- 上次合服时间
        MergeServerManager.m_lastMergeTime = -1
    end
    if MergeServerManager.m_serverLimit == nil then -- 合服范围
        MergeServerManager.m_serverLimit = 0
    end
    if MergeServerManager.m_dstServer == nil then -- 目标服务器
        MergeServerManager.m_dstServer = -1
    end
    if MergeServerManager.m_mergeRease == nil then -- 合服理由
        MergeServerManager.m_mergeRease = ""
    end
    if MergeServerManager.m_state == nil then -- 当前状态
        MergeServerManager.m_state = MergeRequestState.NotRequest
    end
    if MergeServerManager.m_matchTime == nil then -- 匹配时间 小时
        MergeServerManager.m_matchTime = 0
    end
    if MergeServerManager.m_mergeBreak == nil then -- 合服间隔 天
        MergeServerManager.m_mergeBreak = 0
    end
    MergeServerManager.refreshData(params, dataConfig)
end

function MergeServerManager.refreshData(params, dataConfig)
	if params == nil then
        return
    end

    local merge_time = params:objectForKey("merge_time")
    if merge_time ~= nil then
        MergeServerManager.m_lastMergeTime = tonumber(params:valueForKey("merge_time"):getCString()) / 1000
        MyPrint("MergeServerManager.refreshData merge_time is ",MergeServerManager.m_lastMergeTime)
    end

    local dstServer = params:objectForKey("dstServer")
    if dstServer ~= nil then
        MergeServerManager.m_dstServer = tonumber(params:valueForKey("dstServer"):getCString())
        MyPrint("MergeServerManager.refreshData dstServer is ",MergeServerManager.m_dstServer)
    end

    local mergeReason = params:objectForKey("mergeReason")
    if mergeReason ~= nil then
        MergeServerManager.m_mergeRease = params:valueForKey("mergeReason"):getCString()
        MyPrint("MergeServerManager.refreshData mergeReason is ",MergeServerManager.m_mergeRease)
    end

    local state = params:objectForKey("state")
    if state ~= nil then
        MergeServerManager.m_state = tonumber(params:valueForKey("state"):getCString())
        MyPrint("MergeServerManager.refreshData state is ",MergeServerManager.m_state)
    end

    if dataConfig ~= nil then
        local mergeServer = dataConfig:objectForKey("merge_server")
        if mergeServer ~= nil then
            mergeServer = dictToLuaTable(mergeServer)
            if mergeServer ~= nil then
                -- dump(mergeServer, "MergeServerManager.refreshData mergeServer is ")
                MergeServerManager.m_matchTime = tonumber(mergeServer["k1"])
                MergeServerManager.m_mergeBreak = tonumber(mergeServer["k2"])
                MergeServerManager.m_serverLimit = tonumber(mergeServer["k3"])
            end
        end
    end
end

function MergeServerManager.getData()
    local MergeServerGetCommand = MergeServerGetCommand.create()
    MergeServerGetCommand:send()
end

function MergeServerManager.requestMerge(serverId, reason)
    local MergeServerRequestCommand = MergeServerRequestCommand.create(serverId, reason)
    MergeServerRequestCommand:send()
end

function MergeServerManager.purge()
    MergeServerManager.m_lastMergeTime = nil
    MergeServerManager.m_serverLimit = nil
    MergeServerManager.m_dstServer = nil
    MergeServerManager.m_mergeRease = nil
    MergeServerManager.m_state = nil
    MergeServerManager.m_matchTime = nil
    MergeServerManager.m_mergeBreak = nil
end

return MergeServerManager