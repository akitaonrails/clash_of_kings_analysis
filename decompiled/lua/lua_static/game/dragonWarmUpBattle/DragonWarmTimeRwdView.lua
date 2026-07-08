local DragonWarmTimeRwdView = class("DragonWarmTimeRwdView",function ()
    return PopupBaseView:call("create")
end)

function DragonWarmTimeRwdView:create()
    local view = DragonWarmTimeRwdView.new()
    Drequire("game.dragonWarmUpBattle.DragonWarmTimeRwdView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function DragonWarmTimeRwdView:initView()
    local battleLimitInfo = DragonWarmUpManager:getBattleLimitInfo()
    self.nextGiftTime = battleLimitInfo.nextGiftTime or 0
    self.rewardId = battleLimitInfo.nextReward or ""
    if self.nextGiftTime > 0 and self.rewardId ~= "" then
        self.nextGiftTime = self.nextGiftTime + 3 --3秒延迟处理
    end
    self:onEnterFrame()
    return true
end


function DragonWarmTimeRwdView:onEnter()
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
    end, 1, false))
    
    registerScriptObserver(self, self.getDataBack, "msg.dragonWarmUpIcon.refresh")

end

function DragonWarmTimeRwdView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.dragonWarmUpIcon.refresh")
end

function DragonWarmTimeRwdView:getDataBack()
    local battleLimitInfo = DragonWarmUpManager:getBattleLimitInfo()
    self.nextGiftTime = battleLimitInfo.nextGiftTime or 0
    self.rewardId = battleLimitInfo.nextReward or ""
    if self.nextGiftTime > 0 and self.rewardId ~= "" then
        self.nextGiftTime = self.nextGiftTime + 3 --3秒延迟处理
    end
    self:onEnterFrame()
end

function DragonWarmTimeRwdView:onEnterFrame(dt)
    if self.nextGiftTime == 0 then
        return
    end
    local now = getTimeStamp()
    if now <= self.nextGiftTime then
        self.ui.m_timeLabel:setString(getLang("610008",format_time(self.nextGiftTime - now)))
    else
        self.ui.m_timeLabel:setString(getLang("104974"))
    end
end

function DragonWarmTimeRwdView:onClickGetRwd()
    local now = getTimeStamp()
    if self.nextGiftTime ~= 0 and now >= self.nextGiftTime and self.rewardId ~= "" then
        DragonWarmUpManager:sendGetRewardCmd()
    end
end

function DragonWarmTimeRwdView:onCloseButtonClick()
	self:call("closeSelf")
end


return DragonWarmTimeRwdView