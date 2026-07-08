local Music_Daily_Effect = "daily_active_effect" --活跃度音效

local MSG_ACCEPT_WEEKLY_REWARD_FAIL = "msg_acceptweeklyreward_fail"

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local STATE_IDLE    = 1
local STATE_WAITING = 2
local STATE_RUNNING = 3

-- 活动道具转换
local activityRewardConfig = {
	["57753"]={	-- 领主试炼积分
		type = "7",
		itemId="36013853"
	},
	["57771"]={	-- 建筑BP积分
		type = "7",
		itemId="36014056"
	}
}

local NewDailyActiveWeeklyBoxInfoView2025 = class("NewDailyActiveWeeklyBoxInfoView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveWeeklyBoxInfoView2025.__index = NewDailyActiveWeeklyBoxInfoView2025

function NewDailyActiveWeeklyBoxInfoView2025:create(itemId, index)
	local view = NewDailyActiveWeeklyBoxInfoView2025.new()
	if view:initView(itemId, index) then return view end
end

function NewDailyActiveWeeklyBoxInfoView2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveWeeklyBoxInfoView2025:initView(itemId, index)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)
		CCLoadSprite:call("doResourceByCommonIndex", 666, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveWeeklyBoxInfoViewV2.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		self:addChild(node)
		registerNodeEventHandler(self)

		local winSize = getWinSize()
		self:setContentSize(winSize)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_mainNode:setScale(2)
		end

		-- 特权周卡
		if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
			self.m_statusCard:setVisible(true)
			local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DAILY_ACTIVE)
			if effctValue > 0 then
				self.m_statusCardYes:setVisible(true)
				self.m_statusCardNo:setVisible(false)
				self.m_statusCardYesTips:setString(getLang("301145", effctValue))
			else
				self.m_statusCardYes:setVisible(false)
				self.m_statusCardNo:setVisible(false) -- 屏蔽特权周卡购买
				self.m_statusCardNoTips:setString(getLang("301142"))
				CCCommonUtilsForLua:setButtonTitle(self.m_statusCardBuy, getLang("301146"))
			end
		else
			self.m_statusCard:setVisible(false)
		end

		self.m_state = STATE_IDLE
		self.m_itemId = itemId
		self.m_index = index
		self:initBoxInfo()
		self:updateWeeklyReward()

		local listSize = self.m_listNode:getContentSize()
		self.m_tableView = cc.TableView:create(listSize)

		local cellSizeForTable = function(tab, idx)
			return self:cellSizeForTable(tab, idx)
		end
		local tableCellAtIndex = function(tab, idx)
			return self:tableCellAtIndex(tab, idx)
		end
		local numberOfCellsInTableView = function(tab)
			return self:numberOfCellsInTableView(tab)
		end

		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
		self.m_listNode:addChild(self.m_tableView)

		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		if index == 3 then
			self.m_titleTTF:setString(getLang("4249114"))
		elseif index == 2 then
			self.m_titleTTF:setString(getLang("4249113"))
		else
			self.m_titleTTF:setString(getLang("4249112"))
		end
		self.m_rwdInfoLabel:setString(getLang("4249116"))

		return true
	end

	return false
end

function NewDailyActiveWeeklyBoxInfoView2025:initBoxInfo()
	local weeklyBoxInfo = self.ctrl.m_weeklyBoxInfo
	local info = weeklyBoxInfo[self.m_itemId]
	self.scheduleCount = 0

	local state = info.state
	if (state == BOX_COMPLETE) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(true)
	elseif (state == BOX_UN_COMPLETE) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(false)
	elseif (state == BOX_GET_REWARD) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249121"))
		self.m_okBtn:setEnabled(false)
	end

	self.m_data = info.info or {}
	self.m_msgLabel:setString(getLang("4249117", info.point))
end

function NewDailyActiveWeeklyBoxInfoView2025:onOkClick(pSender, pCCControlEvent)
	if self.m_state == STATE_IDLE then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		local weeklyBoxInfo = self.ctrl.m_weeklyBoxInfo
		local info = weeklyBoxInfo[tonumber(self.m_itemId)]
		local state = info.state
		if (state == BOX_COMPLETE) then
			self.m_state = STATE_WAITING
			self.m_okBtn:setEnabled(false)
			self.ctrl:reqWeeklyBoxReward(info.id)

			-- resetting
			local delatTime = cc.DelayTime:create(10.0)
			local function func()
				self.m_state = STATE_IDLE
				self.m_okBtn:setEnabled(true)
			end
			local callFunc = cc.CallFunc:create(func)
			self:runAction(cc.Sequence:create(delatTime, callFunc))

		end
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:doCloseAction()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveWeeklyBoxInfoView2025:reloadData(pObj)
	if self.m_state == STATE_IDLE then
		self:initBoxInfo()
		self.m_tableView:reloadData()
		self:updateWeeklyReward()
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:cellSizeForTable(tab, idx)
	return 542, 80
end

function NewDailyActiveWeeklyBoxInfoView2025:tableCellAtIndex(tab, idx)
	local luaIdx = idx + 1
	if luaIdx > #self.m_data then return end

	local cellData = self.m_data[luaIdx]
	local cell = tab:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(cellData) end
	else
		local node = Drequire("game.NewDailyActive2025.NewDailyActiveBoxInfoCell2025"):create(cellData)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function NewDailyActiveWeeklyBoxInfoView2025:numberOfCellsInTableView(tab)
	return #self.m_data
end

function NewDailyActiveWeeklyBoxInfoView2025:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_WEEKLY_BOX_INIT_2025')

	local function callback2(pObj) self:onAcceptWeeklyRewardSuccess(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, 'MSG_ACCEPT_WEEKLY_REWARD_SUCCESS_2025')

	local function callback3(pObj) self:onAcceptWeeklyRewardFail(pObj) end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler3, 'MSG_ACCEPT_WEEKLY_REWARD_FAIL_2025')
end

function NewDailyActiveWeeklyBoxInfoView2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_WEEKLY_BOX_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_ACCEPT_WEEKLY_REWARD_SUCCESS_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_ACCEPT_WEEKLY_REWARD_FAIL_2025')
end

function NewDailyActiveWeeklyBoxInfoView2025:onCleanup()
	self:unscheduleUpdate()
end

function NewDailyActiveWeeklyBoxInfoView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveWeeklyBoxInfoView2025:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		if self.m_state == STATE_IDLE then
			self:doCloseAction()
		end
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:onAcceptWeeklyRewardSuccess(dict)
	local tab = dictToLuaTable(dict)
	self.ctrl:onGetWeeklyBoxRewardSucceed(self.m_itemId, tonumber(tab.weekTaskScore))

	self.weeklyRewardTab = tab
	self.m_state = STATE_RUNNING
	self.rewardIndex = 0

	local rewardItemId = ""
	local rewardItemNum = 0
	if tab.randomAward and tab.randomAward[1] then
		rewardItemId = tostring(tab.randomAward[1].value.itemId)
		rewardItemNum = tonumber(tab.randomAward[1].value.rewardAdd)
	end

	local weeklyBoxInfo = self.ctrl.m_weeklyBoxInfo
	local info = weeklyBoxInfo[self.m_itemId]
	local weeklyReward = info.weekInfo or {}
	for i = 1, #weeklyReward do
		local value = weeklyReward[i].value
		local itemId = value.id
		local itemNum = tonumber(value.num)
		if itemId == rewardItemId and itemNum == rewardItemNum then
			self.rewardIndex = i
			break
		end
	end
	if 1 <= self.rewardIndex and self.rewardIndex <= 10 then
		self.m_delta = 0
		self.m_curNUm = 1
		self.m_curIndex = 0
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt)
			if not tolua.isnull(self) then
				self:update(dt)
			end
		end, 0.05, false)
	else
		self:callbackAcceptWeeklyRewardSuccess()
	end

end

function NewDailyActiveWeeklyBoxInfoView2025:update(dt)
	self.m_delta = self.m_delta + dt

	if (self.m_curNUm == 3 and self.m_curIndex == self.rewardIndex) or (self.m_curNUm > 3) then
		self:setSelectedWeeklyReward(self.m_curIndex)
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self:callbackAcceptWeeklyRewardSuccess()

	elseif self.m_delta > (4 - self.m_curNUm) * 0.05 - 0.01 then
		self.m_delta = 0

		if self.m_curIndex < 5 then
			self.m_curIndex = self.m_curIndex + 1
		elseif self.m_curIndex == 5 then
			self.m_curIndex = 10
		elseif self.m_curIndex == 6 then
			self.m_curIndex = 1
			self.m_curNUm = self.m_curNUm + 1
		elseif self.m_curIndex > 6 then
			self.m_curIndex = self.m_curIndex - 1
		else
			self.m_curIndex = 0
		end

		self:setSelectedWeeklyReward(self.m_curIndex)
	end

end

function NewDailyActiveWeeklyBoxInfoView2025:setSelectedWeeklyReward(index)
	if 1 <= index and index <= 10 then
		if not self.weeklyRewardNode then
			self:updateWeeklyReward()
		else
			for i = 1, 10 do
				if self.weeklyRewardNode[i] then
					self.weeklyRewardNode[i]:setSelectedState(i == index)
				end
			end
		end
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:callbackAcceptWeeklyRewardSuccess()
	local tab = self.weeklyRewardTab
	if tab then
		local rewardList = {}
		for i, v in ipairs(tab.award) do
			if string.isNilOrEmpty(v.activityId) then
				table.insert(rewardList, v)
			else
				local config = activityRewardConfig[v.activityId]
				table.insert(rewardList, {type=config.type, value={itemId=config.itemId, rewardAdd=v.value}})
				require("game.activity.battlepass6.BattlePassControllerNew").getInstance():reqActivityDataForRedDot()-- 积分变换刷新红点
			end
		end
		for i, v in ipairs(tab.randomAward) do
			table.insert(rewardList, v)
		end
		GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardList), true)
	end
	self.m_state = STATE_IDLE
	self:initBoxInfo()
end

function NewDailyActiveWeeklyBoxInfoView2025:onAcceptWeeklyRewardFail(dict)
	self.m_state = STATE_IDLE
	self.m_okBtn:setEnabled(true)
end

function NewDailyActiveWeeklyBoxInfoView2025:onCloseButtonClick()
	if self.m_state == STATE_IDLE then
		self:doCloseAction()
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:updateWeeklyReward()
	local weeklyBoxInfo = self.ctrl.m_weeklyBoxInfo
	local info = weeklyBoxInfo[tonumber(self.m_itemId)]
	local weeklyReward = info.weekInfo or {}

	if not self.weeklyRewardNode then
		self.weeklyRewardNode = {}
	end
	local size = self.m_iconListNode:getContentSize()
	for i = 1, 10 do
		if self.weeklyRewardNode[i] then
			self.weeklyRewardNode[i]:removeFromParent()
		end
		local cellData = nil
		if i <= #weeklyReward then
			cellData = weeklyReward[i]
		end
		self.weeklyRewardNode[i] = Drequire("game.NewDailyActive2025.NewDailyActiveWeeklyBoxInfoCell2025"):create(cellData)

		local x = math.fmod((i - 1), 5) * size.width / 5
		local y = (1 - math.modf((i - 1) / 5)) * size.height / 2
		self.weeklyRewardNode[i]:setPosition(cc.p(x, y))

		self.m_iconListNode:addChild(self.weeklyRewardNode[i])
	end
end

function NewDailyActiveWeeklyBoxInfoView2025:onStatusCardBuy()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
	PopupViewController:call("removePopupView", self)
end

return NewDailyActiveWeeklyBoxInfoView2025