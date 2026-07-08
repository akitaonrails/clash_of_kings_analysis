--[[ 
    等待匹配对话框
 ]]
local RoomWaitView = class("RoomWaitView", PopupBaseView)

function RoomWaitView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldIntro_face")
    Drequire("game.Battlefield.room.RoomWaitView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    self.frameIndex = 0
    self:initView()
end

function RoomWaitView:initView()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_guide")
    local data = {}
    for k,v in pairs(xmlData or {}) do
        table.insert(data, v)
    end

    local index = math.random(#data)
    self.ui.m_labelDesc:setString(getLang(data[index].describe))

    local sprName = string.format("%s.png", data[index].img)
    local sprFrame = CCLoadSprite:call("getSF", sprName)
    if sprFrame then
        self.ui.m_sprTip:setSpriteFrame(sprFrame)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprTip, 480, true)
    end
end

function RoomWaitView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) 
        self.frameIndex = (self.frameIndex + 1) % 4
        if self.frameIndex == 0 then
            self.ui.m_labelMatching:setString(getLang("170945"))
        elseif self.frameIndex == 1 then
            self.ui.m_labelMatching:setString(string.join("", getLang("170945"), "."))
        elseif self.frameIndex == 2 then
            self.ui.m_labelMatching:setString(string.join("", getLang("170945"), ".."))
        else
            self.ui.m_labelMatching:setString(string.join("", getLang("170945"), "..."))
        end
    end, 1, false)
end

function RoomWaitView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

function RoomWaitView:onClickCancel()
    PopupViewController:call("removeAllPopupView")
end

return RoomWaitView