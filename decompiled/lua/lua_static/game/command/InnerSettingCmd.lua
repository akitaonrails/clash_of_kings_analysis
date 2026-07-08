local innerSettingCmd = {}

local SetRedPackageStatusCommand = class("SetRedPackageStatusCommand", LuaCommandBase)
function SetRedPackageStatusCommand:create(isOn)
    local ret = SetRedPackageStatusCommand.new()
    -- ret:initWithName("equip.show")
    ret:initWithName("sendRedPacket.show")
    ret:putParam("show", CCInteger:create(isOn))
    return ret
end
function SetRedPackageStatusCommand:handleReceive(dict)
    MyPrint("SetRedPackageStatusCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    dump(flag, "SetRedPackageStatusCommand is: ")
    PlayerInfoController:setRedPackState(tonumber(flag.show) or 0)
    return true
end

innerSettingCmd.SetRedPackageStatusCommand = SetRedPackageStatusCommand

--daltoncmd--
local daltoncmd = class("daltoncmd", LuaCommandBase)
function daltoncmd:create(isOn)
    local ret = daltoncmd.new()
    ret:initWithName("colorblind.set")
    ret:putParam("set", CCInteger:create(isOn))
    return ret
end
function daltoncmd:handleReceive(dict)
    MyPrint("daltoncmd:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    if (flag["show"] ~= nil) then
        local show = tonumber(flag["show"])
        if show == 1 then
            playerInfo:setProperty("isDaltonOn", true)
        else
            playerInfo:setProperty("isDaltonOn", false)
        end
    end
    return true
end
innerSettingCmd.daltoncmd = daltoncmd

--bannercmd--
local bannercmd = class("bannercmd", LuaCommandBase)
function bannercmd:create(isOn)
    local ret = bannercmd.new()
    ret:initWithName("banner.set")
    ret:putParam("set", CCInteger:create(isOn))
    return ret
end
function bannercmd:handleReceive(dict)
    MyPrint("bannercmd:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    if (flag["show"] ~= nil) then
        local show = tonumber(flag["show"])
        if show == 1 then
            playerInfo:setProperty("shouldShowBanner", true)
        else
            playerInfo:setProperty("shouldShowBanner", false)
        end
        CCCommonUtilsForLua:call("callChatServericeFunByID", 3)
    end
    return true
end
innerSettingCmd.bannercmd = bannercmd

--medelshowcmd--
local medelshowcmd = class("medelshowcmd", LuaCommandBase)
function medelshowcmd:create(isOn)
    local ret = medelshowcmd.new()
    ret:initWithName("medal.show")
    ret:putParam("show", CCInteger:create(isOn))
    return ret
end
function medelshowcmd:handleReceive(dict)
    MyPrint("medelshowcmd:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end

    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    if (flag["show"] ~= nil) then
        if tonumber(flag["show"]) == 1 then
            playerInfo:setProperty("shouldShowMedal", true)
        else
            playerInfo:setProperty("shouldShowMedal", false)
        end
    end
    return true
end
innerSettingCmd.medelshowcmd = medelshowcmd

--marchPosShowcmd--
local marchPosShowcmd = class("marchPosShowcmd", LuaCommandBase)
function marchPosShowcmd:create(isOn)
    local ret = marchPosShowcmd.new()
    ret:initWithName("march.soldier.show")
    ret:putParam("show", CCInteger:create(isOn))
    return ret
end
function marchPosShowcmd:handleReceive(dict)
    MyPrint("marchPosShowcmd:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end

    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    if (flag["show"] ~= nil) then
        if tonumber(flag["show"]) == 1 then
            playerInfo:setProperty("shouldChangePos", true)
        else
            playerInfo:setProperty("shouldChangePos", false)
        end
    end
    return true
end
innerSettingCmd.marchPosShowcmd = marchPosShowcmd

--supermanDesGetCommand--
local supermanDesGetCommand = class("supermanDesGetCommand", LuaCommandBase)
function supermanDesGetCommand:create(uid, serverId)
    local ret = supermanDesGetCommand.new()
    ret:initWithName("celebrity.desc.get")
    ret:putParam("uid", CCString:create(tostring(uid)))
    ret:putParam("serverId", CCInteger:create(serverId))
    return ret
end
function supermanDesGetCommand:handleReceive(dict)
    MyPrint("supermanDesGetCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end

    if (flag["description"] ~= nil) then
        local desStr = tostring(flag["description"])
        CCSafeNotificationCenter:postNotification("msg_change_superman_tip", CCString:create(desStr))
    end
    return true
end
innerSettingCmd.supermanDesGetCommand = supermanDesGetCommand

--supermanDesSaveCommand--
local supermanDesSaveCommand = class("supermanDesSaveCommand", LuaCommandBase)
function supermanDesSaveCommand:create(desStr)
    local ret = supermanDesSaveCommand.new()
    ret:initWithName("celebrity.desc.save")
    ret:putParam("description", CCString:create(tostring(desStr)))
    return ret
end
function supermanDesSaveCommand:handleReceive(dict)
    MyPrint("supermanDesSaveCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    return true
end
innerSettingCmd.supermanDesSaveCommand = supermanDesSaveCommand

--OfficerPicSmallCommand--
local OfficerPicSmallCommand = class("OfficerPicSmallCommand", LuaCommandBase)
function OfficerPicSmallCommand:create(isSmall)
    local ret = OfficerPicSmallCommand.new()
    ret:initWithName("kingdom.position.small")
    ret:putParam("isSmall", CCInteger:create(isSmall))
    return ret
end
function OfficerPicSmallCommand:handleReceive(dict)
    MyPrint("OfficerPicSmallCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    return true
end
innerSettingCmd.OfficerPicSmallCommand = OfficerPicSmallCommand

--OfficerPicSmallCommand--
local KingNotificationShowCommand = class("KingNotificationShowCommand", LuaCommandBase)
function KingNotificationShowCommand:create(isShow)
    local ret = KingNotificationShowCommand.new()
    ret:initWithName("king.notification.show")
    ret:putParam("isShow", CCInteger:create(isShow))
    return ret
end
function KingNotificationShowCommand:handleReceive(dict)
    MyPrint("KingNotificationShowCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    return true
end
innerSettingCmd.KingNotificationShowCommand = KingNotificationShowCommand

--- 新联盟据点「据点消息 / 离线通知」开关（与 InnerSettingView ISetting_StrongholdMsg 对应）
--- 请求：cmd neutralOp.msg.switch，params.on = 0|1（1 开启，0 关闭）
--- 回包：params.on；错误时走通用 errorCode
local NeutralOpMsgShowCommand = class("NeutralOpMsgShowCommand", LuaCommandBase)
function NeutralOpMsgShowCommand:create(show)
    local ret = NeutralOpMsgShowCommand.new()
    ret:initWithName("neutralOp.msg.switch")
    ret:putParam("on", CCInteger:create(show))
    return ret
end
function NeutralOpMsgShowCommand:handleReceive(dict)
    MyPrint("NeutralOpMsgShowCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if type(flag) == "boolean" then
        return flag
    end
    if flag["on"] ~= nil then
        local on = tonumber(flag["on"]) == 1
        cc.UserDefault:getInstance():setBoolForKey("ISetting_StrongholdMsg", on)
        cc.UserDefault:getInstance():flush()
        CCSafeNotificationCenter:postNotification("MSG_NEUTRAL_OP_MSG_SHOW_CHANGED")
    end
    return true
end
innerSettingCmd.NeutralOpMsgShowCommand = NeutralOpMsgShowCommand

local InformationClearCommand = class("InformationClearCommand", LuaCommandBase)
function InformationClearCommand:req()
    local ret = InformationClearCommand.new()
    ret:initWithName("information.clear")
    ret:send()
end
function InformationClearCommand:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    LuaController:flyHint("", "", getLang("6100056"))  --6100056=删除个人信息成功
    return true
end
innerSettingCmd.InformationClearCommand = InformationClearCommand

return innerSettingCmd