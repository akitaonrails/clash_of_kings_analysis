--文明建筑上先祖祝福按钮
local ActivityBlessingBuildingNode = class("ActivityBlessingBuildingNode", cc.Node)

function ActivityBlessingBuildingNode:create(param)
    local node = ActivityBlessingBuildingNode.new()
    node:initView(param)
end

function ActivityBlessingBuildingNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_parentNode = param:objectForKey("parentNode")
    self.actId = param:valueForKey("actId"):getCString()
    self.endTime = 0
    self.abCtrl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
    self.m_parentNode:removeAllChildren()
    self.m_parentNode:addChild(self)
    self:refreshNode()
end

function ActivityBlessingBuildingNode:refreshNode()
    local inAct = false
	local now = WorldController:call("getInstance"):call("getTime")
    if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
        self.endTime = self.abCtrl.inAncestorEndTime
        if self.endTime > now then
		    self.abCtrl.isActOutTime1 = false
        else
            self.abCtrl.isActOutTime1 = true
        end
        inAct = self.abCtrl.inAncestorActi
	else
        self.endTime = self.abCtrl.inSageEndTime
		if self.endTime > now then
		    self.abCtrl.isActOutTime2 = false
        else
            self.abCtrl.isActOutTime2 = true
        end
        inAct = self.abCtrl.inSageActi
	end

    if inAct and self.endTime > now then
        self:showInfo()
    else
        self:removeAllChildren()
    end
end

function ActivityBlessingBuildingNode:showInfo()
    self:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    local spr = nil
    if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
        spr = CCLoadSprite:call("createSprite", "ab_enter_icon.png")
        spr:setPosition(ccp(0, 0))
        self:addChild(spr)
        spr:setScale(1.2)
    else
        local spr1 = CCLoadSprite:call("createSprite", "new_iconBg.png")
        spr = CCLoadSprite:call("createSprite", "sb_enter_icon.png")
        self:addChild(spr1)
        self:addChild(spr)
        spr1:setScale(1.2)
        spr:setScale(1.2)
    end

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
    btn:setPreferredSize(spr:getContentSize())
    btn:addHandleOfControlEvent(function (pSender)
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
        local view = Drequire("game.civilization.BlessingNew.ActivityBlessingView"):create(self.actId)
        PopupViewController:addPopupInView(view)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self:addChild(btn)
    if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
        self:setPositionY(30)
    else
        self:setPosition(self:getPositionByRaceType())
    end

    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    --启动计时器，活动结束时消除图标
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))
end

function ActivityBlessingBuildingNode:getPositionByRaceType()
    local posArr = {
        [0] = ccp(0,380), --龙裔文明
        [1] = ccp(75,380), --维京文明 
        [2] = ccp(0,380), --大和文明
        [3] = ccp(0,380), --华夏文明
        [4] = ccp(-25,230), --阿拉伯文明
    }
    local race = CCCommonUtilsForLua:call("RACETYPE")
    return posArr[race] or ccp(0, 380)
end

--活动倒计时
function ActivityBlessingBuildingNode:updateTime(dt)
	local isOutTime = false
	local now = WorldController:call("getInstance"):call("getTime")
    if self.endTime and self.endTime >= 0 and self.endTime > now then
		isOutTime = false
	else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
		end
		isOutTime = true
    end

	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		self.abCtrl.isActOutTime1 = isOutTime
	else
		self.abCtrl.isActOutTime2 = isOutTime
	end

    if isOutTime then
        self:removeAllChildren()
    end
end

function ActivityBlessingBuildingNode:onEnter()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function ActivityBlessingBuildingNode:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

return ActivityBlessingBuildingNode