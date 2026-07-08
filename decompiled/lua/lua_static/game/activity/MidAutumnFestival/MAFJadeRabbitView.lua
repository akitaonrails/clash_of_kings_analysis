local MAFJadeRabbitView = class("MAFJadeRabbitView", function()
	return cc.Layer:create()
end)

local MAFJadeRabbitCtl = require("game.activity.MidAutumnFestival.MAFJadeRabbitController").getInstance()

function MAFJadeRabbitView:create()
	local view = MAFJadeRabbitView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	Drequire("game.activity.MidAutumnFestival.MAFJadeRabbitView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function MAFJadeRabbitView:initView()
	self.ui.m_rewardTips:setString(getLang("4249739")) -- 4249739=拜访可能获得奖励
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4249717")) -- 4249717=前往
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_exchangeBtn, getLang("4249742")) -- 4249742=兑换奖励

	self:updateUI()

	-- 打开界面即请求数据
	MAFJadeRabbitCtl:requestJadeRabbitInfo()
	return true
end

function MAFJadeRabbitView:onEnter()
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
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_MID_AUTUMN_FESTIVAL_JADE_RABBIT")
end

function MAFJadeRabbitView:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
	end
	if MAFJadeRabbitCtl:getJadeRabbitState() == 0 then
		self.ui.m_content2:setString(getLang("4249738", CC_SECTOA(self.m_leftTime))) -- 4249738=下一次出现时间{0}
	else
		self.ui.m_content2:setString(getLang("4249741", CC_SECTOA(self.m_leftTime))) -- 4249741=玉兔离开倒计时{0}
	end
	if self.m_leftTime <= 0 then
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		end
		MAFJadeRabbitCtl:requestJadeRabbitInfo()
	end
end

function MAFJadeRabbitView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_MID_AUTUMN_FESTIVAL_JADE_RABBIT")
end

function MAFJadeRabbitView:updateUI()
	if MAFJadeRabbitCtl:getJadeRabbitState() == 0 then
		self.ui.m_content1:setString(getLang("4249737")) -- 4249737=玉兔还未出现
	else
		local pointIndex = MAFJadeRabbitCtl:getJadeRabbitPositionIndex()
		local point = WorldController:call('getPointByIndex', pointIndex)
		self.ui.m_content1:setString(getLang("4249740", "(" .. point.x .. "," .. point.y .. ")")) -- 4249740=玉兔已出现{0}
	end

	self.m_leftTime = MAFJadeRabbitCtl:getJadeRabbitRefreshTime() - GlobalData:call("getTimeStamp")

	self:onEnterFrame(0)
	if self.m_leftTime > 0 then
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:onEnterFrame(dt)
		end, 1, false))
	end

	self:setReward(MAFJadeRabbitCtl:getJadeRabbitRewardId())
end

function MAFJadeRabbitView:onClickGoto()
	if MAFJadeRabbitCtl:getJadeRabbitState() == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249743")) -- 4249743=玉兔还未出现，请耐心等待
	else
		cc.UserDefault:getInstance():setIntegerForKey("last_jade_rabbit_visiting_time", GlobalData:call("getTimeStamp"))
		cc.UserDefault:getInstance():flush()
		CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_TIPS_UPDATE")

		PopupViewController:call("forceClearAll", true)
		local pointIndex = MAFJadeRabbitCtl:getJadeRabbitPositionIndex()
		if SceneController:call("getCurrentSceneId") == 11 then
			local point = WorldController:call("getPointByIndex", pointIndex)
			WorldMapView:call("gotoTilePoint", point)
			WorldMapView:call("openTilePanel", pointIndex)
		else
			SceneController:call("gotoScene", 11, false, true, pointIndex)
		end
	end
end

function MAFJadeRabbitView:onClickExchange()
	if ActivityController.getInstance():isActivityOpen("57189") then
		local curView = PopupViewController:call("getCurrentPopupView")
		ActivityController.getInstance():openActUI("57189")
		PopupViewController:call("removePopupView", curView)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249750")) -- 4249750=兑换商店将在9-22日开启
	end
end

function MAFJadeRabbitView:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", rewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

return MAFJadeRabbitView