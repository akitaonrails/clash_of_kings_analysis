local RoomManager = class("RoomManager")
local s_roomManager = nil

function RoomManager.getInstance()
    if not s_roomManager then
        s_roomManager = RoomManager.new()
    end
    return s_roomManager
end

function RoomManager:ctor()
end

function RoomManager:lazyInitConfig()
    self.phaseConfig = CCCommonUtilsForLua:getGroupByKey("war_trial_rank")
end

-- 模式：1-房间 2-队伍
function RoomManager:getMode()
    return 2
end

function RoomManager:getPhaseName(phaseId)
    if not self.phaseConfig then
        self:lazyInitConfig()
    end

    local phaseName = ""
    if self.phaseConfig[phaseId] then
        phaseName = self.phaseConfig[phaseId].name
    end

    return phaseName
end

function RoomManager:getPhaseIcon(phaseId)
    if not self.phaseConfig then
        self:lazyInitConfig()
    end

    local phaseIcon = ""
    if self.phaseConfig[phaseId] then
        phaseIcon = self.phaseConfig[phaseId].icon
    end

    return phaseIcon
end

function RoomManager:getPhaseIconS(phaseId)
    if not self.phaseConfig then
        self:lazyInitConfig()
    end

    local smallIcon = ""
    if self.phaseConfig[phaseId] then
        smallIcon = self.phaseConfig[phaseId].smallIcon
    end

    return smallIcon
end

function RoomManager:getPhaseStar(phaseId)
    if not self.phaseConfig then
        self:lazyInitConfig()
    end

    local star = 3
    if self.phaseConfig[phaseId] then
        star = atoi(self.phaseConfig[phaseId].star)
    end

    return star
end

function RoomManager:getPhaseData(phaseId)
    if not self.phaseConfig then
        self:lazyInitConfig()
    end

    return self.phaseConfig[phaseId]
end

function RoomManager:showView()
    if DynamicResourceController2:call("checkDynamicResource", "Battlefield_face") then
        CCLoadSprite:call("loadDynamicResourceByName", "Battlefield_face")
        CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldRoom_face")
        local view = Drequire("game.Battlefield.room.RoomDoorView").new()
        PopupViewController:addPopupInView(view)
	else
		--E100091=领主大人，资源下载中，请稍后尝试操作。
		DynamicResourceController2:call("bringFront", "Battlefield_face")
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    end
end

function RoomManager:openRoom(data)
    if self:getMode() == 1 then
        local view = Drequire("game.Battlefield.room.RoomInnerView").new(data)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.Battlefield.room.RoomInner2View").new(data)
        PopupViewController:addPopupInView(view)
    end
end

function RoomManager:playIconAni(x, y)
    local aniView = Drequire("game.Battlefield.room.BattlefieldIconAni").new(x, y)
    PopupViewController:call("addPopupOrPushView", aniView)
end

function RoomManager:checkIconAppear()
    local actObj = ActivityController:call("getActObj", "57600")
    if actObj then
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        local worldTime = getWorldTime()
        if startTime < worldTime and worldTime < endTime then
            local showLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "war_kills","k2"))
            local mainCityLevel = GlobalDataCtr.getMainCityLevel()
            if mainCityLevel == showLimit then
                self:tryCreateInVisiIcon()
            end
        end
    end
end

function RoomManager:checkIcon()
    local funOpen = FunOpenController:isOpen(FUN_ICON_UI_CrossServer)
    if funOpen then return end

    local actObj = ActivityController:call("getActObj", "57600")
    if actObj then
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        local worldTime = getWorldTime()
        if startTime < worldTime and worldTime < endTime then
            local showLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "war_kills","k2"))
            local mainCityLevel = GlobalDataCtr.getMainCityLevel()
            if mainCityLevel >= showLimit then
                self:tryCreateIcon()
            end
        end
    end
end

function RoomManager:getIconConfig()
	return { iconName = "game.Battlefield.room.BattlefieldIcon", iconType = 2, order = 0, alone = 1}
end

function RoomManager:getInVisIconConfig()
    local function callback(x, y) self:playIconAni(x, y) end
    return { iconName = "game.Battlefield.room.BattlefieldIcon", iconType = 2, order = 0, alone = 1, data = {["hide"] = true, ["callback"] = callback} }
end

function RoomManager:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function RoomManager:tryCreateInVisiIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getInVisIconConfig(), eventType = "create"})
end

function RoomManager:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

-------收发协议--------
function RoomManager:reqBaseData()
    Drequire("game.Battlefield.room.RoomProtocols"):reqBaseData()
end

function RoomManager:reqRoomList()
    Drequire("game.Battlefield.room.RoomProtocols"):reqRoomList()
end

function RoomManager:reqRoomInfo()
    Drequire("game.Battlefield.room.RoomProtocols"):reqRoomInfo()
end

function RoomManager:createRoom(total, tMax, key, mode)
    Drequire("game.Battlefield.room.RoomProtocols"):createRoom(total, tMax, key, mode)
end

function RoomManager:setRoom(key)
    Drequire("game.Battlefield.room.RoomProtocols"):setRoom(key)
end

function RoomManager:joinRoom(id, key)
    GameController:call("showWaitInterface")
    Drequire("game.Battlefield.room.RoomProtocols"):joinRoom(id, key)
end

function RoomManager:quickJoin()
    Drequire("game.Battlefield.room.RoomProtocols"):quickJoin()
end

function RoomManager:leaveRoom()
    Drequire("game.Battlefield.room.RoomProtocols"):leaveRoom()
end

function RoomManager:exchangeSolt(team, pos)
    if self:getMode() == 1 then
        Drequire("game.Battlefield.room.RoomProtocols"):exchangeSolt(team, pos)
    end
end

function RoomManager:knockPlayer(uid)
    Drequire("game.Battlefield.room.RoomProtocols"):knockPlayer(uid)
end

function RoomManager:startMatch()
    Drequire("game.Battlefield.room.RoomProtocols"):startMatch()
end

function RoomManager:cancelMatch()
    Drequire("game.Battlefield.room.RoomProtocols"):cancelMatch()
end

--简易聊天
function RoomManager:reqChatList()
    Drequire("game.Battlefield.room.RoomProtocols"):reqChatList()
end

function RoomManager:sendChat(msgId)
    Drequire("game.Battlefield.room.RoomProtocols"):sendChat(msgId)
end

function RoomManager:onPushRoomChange(dict)
    local start = false
    local obj = dict:objectForKey("start")
    if obj then
        local bObj = tolua.cast(obj, "CCBool")
        if bObj then
            start = bObj:getValue()
        end
    end

    if start then
        local curView = PopupViewController:call("getCurrentPopupView")
        if (not curView) or (curView and curView.__cname and curView.__cname ~= "RoomInnerView" and curView.__cname ~= "RoomInner2View" and curView.__cname ~= "RoomWaitView") then
            local function cofirm() BattlefieldController.getInstance():reqAncestralTestEnter() end
            local tmpTime = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "war_kills","k3"))
            if tmpTime == 0 then tmpTime = 10 end
            --52145765=血色战场即将开始，是否前往战斗   108659=剩余时间：
            local dialog = YesNoDialog:call("showTimeWithDes", getLang("52145765"), getLang("108659"), tmpTime )
            dialog:call("showCancelButton", true)
            dialog:call("setYesButtonTitle", getLang("139501")) --139501=忽略
            dialog:call("setNoButtonTitle", getLang("4514015")) --4514015=进入战场
            dialog:call("setNoCallback", cc.CallFunc:create(cofirm))
            dialog:call("setYesText", "")
            return
        end
    end

    CCSafeNotificationCenter:postNotification("msg.pubg.roomChange", dict)
end

return RoomManager