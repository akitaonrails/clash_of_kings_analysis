local MAFHeavenlyDogView = class("MAFHeavenlyDogView", function()
	return cc.Layer:create()
end)

local MAFHeavenlyDogCtl = require("game.activity.MidAutumnFestival.MAFHeavenlyDogController").getInstance()

function MAFHeavenlyDogView:create()
	local view = MAFHeavenlyDogView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	Drequire("game.activity.MidAutumnFestival.MAFHeavenlyDogView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function MAFHeavenlyDogView:initView()
	local scrollViewSize = self.ui.m_listNode:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_listNode:addChild(scrollView)

	-- 4249731=全服击杀天狗可获得奖励\n当击杀数达到1000时，愤怒的天狗王会出现在地图上\n击杀天狗只消耗5点体力
	local contentLabel = cc.Label:createWithSystemFont(getLang("4249731"), "Helvetica", 20, cc.size(scrollViewSize.width, 0))
	contentLabel:setAnchorPoint(ccp(0, 1))
	scrollView:addChild(contentLabel)

	local scrollContentHeight = contentLabel:getContentSize().height
	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4249717")) -- 4249717=前往

	self:updateUI()

	-- 打开界面即请求数据
	MAFHeavenlyDogCtl:requestHeavenlyDogData()
	return true
end

function MAFHeavenlyDogView:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_MID_AUTUMN_FESTIVAL_HEAVENLY_DOG")
end

function MAFHeavenlyDogView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_MID_AUTUMN_FESTIVAL_HEAVENLY_DOG")
end

function MAFHeavenlyDogView:updateUI()
	local data = MAFHeavenlyDogCtl:getHeavenlyDogData()
	self.ui.m_nodeProgress:removeAllChildren()
	if data and #data > 0 then 
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:addChild(view)
		end
	end
end

function MAFHeavenlyDogView:onClickGoto()
	-- TODO
	PopupViewController:call("forceClearAll", true)
	if SceneController:call("getCurrentSceneId") == 11 then
	else
		SceneController:call("gotoScene", 11)
	end
end

return MAFHeavenlyDogView