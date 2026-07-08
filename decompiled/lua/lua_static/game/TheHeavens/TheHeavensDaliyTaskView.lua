-- 天空之境日常任务

local TheHeavensDaliyTaskView = class("TheHeavensDaliyTaskView",
	function()
		return PopupBaseView:create()
	end
)

function TheHeavensDaliyTaskView:create()
	local view = TheHeavensDaliyTaskView.new()
	Drequire("game.TheHeavens.TheHeavensDaliyTaskView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function TheHeavensDaliyTaskView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.ui.m_nodeMonthCard:setVisible(self.thCtrl:isUIV2NewOpen())
	self:sendCmdGetData()

	return true
end

function TheHeavensDaliyTaskView:sendCmdGetData()
	self.thCtrl:requestOpenTask()
end

function TheHeavensDaliyTaskView:updateView(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "TheHeavensDaliyTaskView:updateView", 10)
	self.m_arrInfo = self.thCtrl:getTaskData(tbl.tasks)
	self.ui:setTableViewDataSource("m_listTableView", self.m_arrInfo)

	self.ui.m_lblMonthCardDes1:setVisible(self.thCtrl:getWeekCardLeftDay() <= 0)
	self.ui.m_lblMonthCardDes2:setVisible(self.thCtrl:getWeekCardLeftDay() > 0)
	self.ui.m_btnBuyMonthCard:setVisible(self.thCtrl:getWeekCardLeftDay() <= 0)
end

function TheHeavensDaliyTaskView:onEnter( )
	registerScriptObserver(self, self.updateView, "MsgTheHeavensOpenTaskCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensGetTaskRewardCommand")
end

function TheHeavensDaliyTaskView:onExit( )
	unregisterScriptObserver(self, "MsgTheHeavensOpenTaskCommand")
	unregisterScriptObserver(self, "MsgTheHeavensGetTaskRewardCommand")
end

function TheHeavensDaliyTaskView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensDaliyTaskView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensDaliyTaskView:onCloseButtonClick()
	self:call("closeSelf")
end

function TheHeavensDaliyTaskView:onClickBuyMonthCard()
	self:onCloseButtonClick()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
		if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
			local param = {index = 2,subIndex = 2}
		    require("game.kpiCenter.kpiCenterController").showMainView(param)
		else
			CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
		end
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create("765987"), "id")
	--postNotification("integrateMonthCardView:setOffsetView", dict)
end

return TheHeavensDaliyTaskView