local FourthAnniversaryRegisterView = class("FourthAnniversaryRegisterView", function()
	return cc.Layer:create()
end)

Drequire("game.activity.FourthAnniversary.FourthAnniversaryCmd")

function FourthAnniversaryRegisterView:create(parent)
	local view = FourthAnniversaryRegisterView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryRegisterView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

function FourthAnniversaryRegisterView:initView(parent)
	self.m_parent = parent

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.ui.m_tipsLbl:setString(getLang("4249501"))
	self.ui.m_rewardMaskLabel:setString(getLang("4249602"))

	self:updateUI()

	local cmd = FourthAnniversaryRefresh.create()
	cmd:send()

	local cmd2 = FourthAnniversaryGetRecord.create()
	cmd2:send()

	return true
end

function FourthAnniversaryRegisterView:onEnter()
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	local function callback2() self:updateUI() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")

	local function callback3()
		local delayTime = cc.DelayTime:create(2)
		local callfun = cc.CallFunc:create(function()
			local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
			if FourthAnniversaryData.m_registerReceived then
				local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryRecordView"):create()
				PopupViewController:addPopupView(view)
			end
		end)
		self:runAction(cc.Sequence:create(delayTime, callfun))
	end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "FOURTH_ANNIVERSARY_REGISTER_SUCCEED")

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local plistPath = rootPath .. "skinparticle/"
	local tblParticle = {
		{"4zhounian_1.plist", 0, -10},
		{"4zhounian_2.plist", 0, 0},
		{"4zhounian_3.plist", 0, 0},
		{"4zhounian_4.plist", 0, 0}
	}
	for k, v in pairs(tblParticle) do
		local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_logoNode:addChild(particle)
		end
	end
end

function FourthAnniversaryRegisterView:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
	else
		self.m_leftTime = 0
	end
	self.ui.m_timeLbl:setString(getLang("4249502", CC_SECTOA(self.m_leftTime)))
end

function FourthAnniversaryRegisterView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FOURTH_ANNIVERSARY_REGISTER_SUCCEED")
end

function FourthAnniversaryRegisterView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FourthAnniversaryRegisterView:onTouchEnded(x, y)
	if  isTouchInside(self.ui.m_logoTouchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		if self.ui.m_logoNode:isVisible() then
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryRecordView"):create()
			PopupViewController:addPopupView(view)
		end
	elseif isTouchInside(self.ui.m_heroTouchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
		local datalist =
		{
			[1] = FourthAnniversaryData.m_registerHeroId
		}
		local view = Drequire("game.hero.NewUI_v2.HeroMainView"):create(FourthAnniversaryData.m_registerHeroId, datalist)
		PopupViewController:addPopupInView(view)
		PopupViewController:call("removePopupView", self.m_parent)
	end
end

function FourthAnniversaryRegisterView:updateUI()
	GameController:call("getInstance"):call("removeWaitInterface")
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()

	local registerCurTimes = tonumber(FourthAnniversaryData.m_registerCurTimes)
	local registerMaxTimes = tonumber(FourthAnniversaryData.m_registerMaxTimes)
	if registerMaxTimes < 1 then
		registerMaxTimes = 1
	end
	if registerCurTimes > registerMaxTimes then
		registerCurTimes = registerMaxTimes
	end
	local scale = registerCurTimes / registerMaxTimes
	if scale < 0 then scale = 0 end
	if scale > 1 then scale = 1 end
	self.ui.m_progressBar:setScaleX(scale)
	self.ui.m_progressLbl:setString(registerCurTimes .. "/" .. registerMaxTimes)

	local now = GlobalData:call("getTimeStamp")
	self.m_leftTime = FourthAnniversaryData.m_endTime / 1000 - now
	self:setReward(FourthAnniversaryData.m_registerRewardId)
	self:onEnterFrame(0)

	if FourthAnniversaryData.m_registerReceived then
		self.ui.m_rewardMaskNode:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_registerBtn, getLang("4249507"))
	else
		self.ui.m_rewardMaskNode:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_registerBtn, getLang("4249503"))
	end

	local numOfCountdownDays = FourthAnniversaryData:getNumOfCountdownDays()
	if numOfCountdownDays > 0 then
		self.ui.m_logoNode:setVisible(false)
		self.ui.m_countdownNode:setVisible(true)
		self.ui.m_countdownLbl:setString(getLang("4249598", numOfCountdownDays))
	else
		self.ui.m_logoNode:setVisible(true)
		self.ui.m_countdownNode:setVisible(false)
	end
end

function FourthAnniversaryRegisterView:onClickRegister()
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	if FourthAnniversaryData.m_registerReceived then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryRecordView"):create()
		PopupViewController:addPopupView(view)
	else
		GameController:call("getInstance"):call("showWaitInterface")
		local cmd = FourthAnniversaryMakesign.create()
		cmd:send()
	end
end

function FourthAnniversaryRegisterView:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", rewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

return FourthAnniversaryRegisterView