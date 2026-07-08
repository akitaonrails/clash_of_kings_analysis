--联盟求援
local AllianceAFHController = class("AllianceAFHController")
local _AllianceAFHController = _AllianceAFHController or nil

--------------------------COMMAND-------------------------------------
--获取求援时间戳
local GetPlayerAFHTimeCMD = class("GetPlayerAFHTimeCMD",LuaCommandBase)
function GetPlayerAFHTimeCMD.create()
    local ret = GetPlayerAFHTimeCMD.new()
    ret:initWithName("alquick.data")
    ret:send()
end

function GetPlayerAFHTimeCMD:handleReceive(dict)
    Dprint("GetPlayerAFHTimeCMD:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GetPlayerAFHTimeCMD:handle error+++")
        return tbl
    end
    -- dump(tbl, "GetPlayerAFHTimeCMD:handleReceive+++ ")
    AllianceAFHController.getInstance():ackTimeData(tbl)
    return true
end

--发起求助
local SendAFHCMD = class("SendAFHCMD",LuaCommandBase)
function SendAFHCMD.create()
    local ret = SendAFHCMD.new()
    ret:initWithName("alquick.call")
    ret:send()
end

function SendAFHCMD:handleReceive(dict)
    Dprint("SendAFHCMD:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("SendAFHCMD:handle error+++")
        return tbl
    end
    CCCommonUtilsForLua:call("flyHint","","",getLang("610004"))
    AllianceAFHController.getInstance():ackTimeData(tbl)    
    return true
end

--------------------------COMMAND-------------------------------------

function AllianceAFHController:getInstance()
    if not _AllianceAFHController then 
        _AllianceAFHController = AllianceAFHController.new()          
    end
    return _AllianceAFHController
end

--登录后请求
function AllianceAFHController:reqPlayerAFHData()
    GetPlayerAFHTimeCMD.create()
end

--[[ 
    nextCallHelpTime|long  下次可以求助的时间戳
 ]]
function AllianceAFHController:ackTimeData(tbl)
    -- dump(tbl,"hxq tbl is")         
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    -- local myUid = playerInfo:getProperty("uid")
    if tbl.nextCallHelpTime then
        playerInfo:setProperty("nextCallHelpTime",tonumber(tbl.nextCallHelpTime))
    end
end

function AllianceAFHController:onClickAFHBtn()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local nextCallHelpTime = playerInfo:getProperty("nextCallHelpTime")/1000
    local now = getTimeStamp()
    if nextCallHelpTime < now then
        local function confirmFunc()
            SendAFHCMD.create()
            self:sendHelpMSG()                      
        end
        local dialog = YesNoDialog:call("show", getLang("610003"), cc.CallFunc:create(confirmFunc))
        dialog:call("setYesButtonTitle", getLang("610007")) --610007=求援
    end
end

function AllianceAFHController:sendHelpMSG()
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "610005", {}, "AllianceAFHShare", uid)
end

return AllianceAFHController
