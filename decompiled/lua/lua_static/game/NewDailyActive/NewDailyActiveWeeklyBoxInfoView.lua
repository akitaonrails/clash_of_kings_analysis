Drequire("game.NewDailyActive.NewDailyActiveHelper")

local Music_Daily_Effect = "daily_active_effect" --活跃度音效
local DAILYQEUST_WEEKLY_BOX_INIT = "DAILYQEUST_WEEKLY_BOX_INIT"

local MSG_ACCEPT_WEEKLY_REWARD_SUCCESS = "msg_acceptweeklyreward_success"
local MSG_ACCEPT_WEEKLY_REWARD_FAIL = "msg_acceptweeklyreward_fail"

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local STATE_IDLE    = 1
local STATE_WAITING = 2
local STATE_RUNNING = 3

local NewDailyActiveWeeklyBoxInfoView = class("NewDailyActiveWeeklyBoxInfoView",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveWeeklyBoxInfoView.__index = NewDailyActiveWeeklyBoxInfoView

function NewDailyActiveWeeklyBoxInfoView:create(itemId, index)
	local view = NewDailyActiveWeeklyBoxInfoView.new()
	if (view:initView(itemId, index)) then
		return view
	end
end

function NewDailyActiveWeeklyBoxInfoView:initView(itemId, index)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveWeeklyBoxInfoView.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		
	    local function onNodeEvent(event)
	        if event == "enter" then
	            self:onEnter()
	        elseif event == "exit" then
	            self:onExit()
	        elseif event == "cleanup" then
	            self:onCleanup()
	        end
	    end

	    node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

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
				self.m_statusCardNo:setVisible(true)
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
		--self.m_listNode:addChild(self.m_tableView)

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

function NewDailyActiveWeeklyBoxInfoView:initBoxInfo()
	local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
	local info = weeklyBoxInfo[tonumber(self.m_itemId)]
	-- self.m_titleTTF:setVisible(true)
	-- self.m_congratureNode:setVisible(false)
	self.scheduleCount = 0

	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		-- self.m_titleTTF:setVisible(false)
		-- self.m_congratuTTF:setString(getLang("107502"))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(true)
		-- self.m_congratureNode:setVisible(true)
		-- self:addParticle()
	elseif (state == BOX_UN_COMPLETE) then
		-- self.m_titleTTF:setString(getLang("133267", tostring(self.m_index)))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(false)
	elseif (state == BOX_GET_REWARD) then
		-- self.m_titleTTF:setString(getLang("133109"))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249121"))
		self.m_okBtn:setEnabled(false)
	end

	self.m_data = info:getProperty("reward")

	local point = info:getProperty("point")
	self.m_msgLabel:setString(getLang("4249117", tostring(point)))

end

function NewDailyActiveWeeklyBoxInfoView:onOkClick(pSender, pCCControlEvent)
	if self.m_state == STATE_IDLE then
		local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
		local info = weeklyBoxInfo[tonumber(self.m_itemId)]
		local state = info:getProperty("state")
		if (state == BOX_COMPLETE) then
			self.m_state = STATE_WAITING
			self.m_okBtn:setEnabled(false)
			local cmd = AcceptWeeklyRewardCommand.new(info:getProperty("rdId"))
			cmd:send()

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

function NewDailyActiveWeeklyBoxInfoView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

--[[
function NewDailyActiveWeeklyBoxInfoView:addParticle()
	for i = 1, 6 do
		local path = string.format("DailyActivity_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		if (i < 4) then
			self.m_particleNode1:addChild(particle)
		else
			self.m_particleNode2:addChild(particle)
		end
	end

	self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:playGiftAnim() end, 0.2, false)
	SoundController:call("sharedSound"):call("playEffects", Music_Daily_Effect)
end

function NewDailyActiveWeeklyBoxInfoView:playGiftAnim(dt)
	local newBatch = ParticleController:call("createParticleBatch")
	for i = 1, 4 do
		local path = string.format("Fireworks_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		newBatch:addChild(particle)
	end

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	-- local x = math.random(1, math.huge) % winSize.width
	-- local y = math.random(1, math.huge) % winSize.height
	local x = math.random(1, 65535) % winSize.width --math.huge返回的值不可用，zhulihua
	local y = math.random(1, 65535) % winSize.height

	newBatch:setPosition(ccp(x, y))
	self:addChild(newBatch)

	self.scheduleCount = self.scheduleCount + 1

	if (self.scheduleCount == 5) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end
]]--

function NewDailyActiveWeeklyBoxInfoView:reloadData(pObj)
	if self.m_state == STATE_IDLE then
		self:initBoxInfo()
		self.m_tableView:reloadData()
		self:updateWeeklyReward()
	end
end

function NewDailyActiveWeeklyBoxInfoView:cellSizeForTable(tab, idx)
	return 548, 70
end

function NewDailyActiveWeeklyBoxInfoView:tableCellAtIndex(tab, idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = tab:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(dict) end
	else
		Drequire "game.NewDailyActive.NewDailyActiveBoxInfoCell"
		local node = NewDailyActiveBoxInfoCell:create(dict)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function NewDailyActiveWeeklyBoxInfoView:numberOfCellsInTableView(tab)
	--MyPrint("NewDailyActiveWeeklyBoxInfoView numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function NewDailyActiveWeeklyBoxInfoView:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_WEEKLY_BOX_INIT)

	local function callback2(pObj) self:onAcceptWeeklyRewardSuccess(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, MSG_ACCEPT_WEEKLY_REWARD_SUCCESS)

	local function callback3(pObj) self:onAcceptWeeklyRewardFail(pObj) end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler3, MSG_ACCEPT_WEEKLY_REWARD_FAIL)
end

function NewDailyActiveWeeklyBoxInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_WEEKLY_BOX_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ACCEPT_WEEKLY_REWARD_SUCCESS)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ACCEPT_WEEKLY_REWARD_FAIL)
	-- if self.giftAniSchedule then 
	-- 	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	-- end
end

function NewDailyActiveWeeklyBoxInfoView:onCleanup()
	self:unscheduleUpdate()
end

function NewDailyActiveWeeklyBoxInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveWeeklyBoxInfoView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		if self.m_state == STATE_IDLE then
			self:doCloseAction()
		end
	end
end

function NewDailyActiveWeeklyBoxInfoView:onAcceptWeeklyRewardSuccess(dict)
	local tab = dictToLuaTable(dict)
	-- dump(tab, "AcceptWeeklyReward tab")
	-- dump(tab.award, "AcceptWeeklyReward tab.award")
	-- dump(tab.randomAward, "AcceptWeeklyReward tab.randomAward")

	DailyActiveController:call("onGetWeeklyBoxRewardSucceed", tostring(self.m_itemId), tonumber(tab.weekTaskScore))

	self.weeklyRewardTab = tab
	self.m_state = STATE_RUNNING

	self.rewardIndex = 0

	local rewardItemId = ""
	local rewardItemNum = 0
	if tab.randomAward and tab.randomAward[1] then
		rewardItemId = tostring(tab.randomAward[1].value.itemId)
		rewardItemNum = tonumber(tab.randomAward[1].value.rewardAdd)
	end

	local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
	local info = weeklyBoxInfo[tonumber(self.m_itemId)]
	local weeklyReward = info:getProperty("weeklyReward")
	for i = 1, weeklyReward:count() do
		local dict = weeklyReward:objectAtIndex(i - 1)
		local value = dict:objectForKey("value")
		local itemId = tostring(value:valueForKey("id"):getCString())
		local itemNum = tonumber(value:valueForKey("num"):intValue())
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

function NewDailyActiveWeeklyBoxInfoView:update(dt)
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

function NewDailyActiveWeeklyBoxInfoView:setSelectedWeeklyReward(index)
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

function NewDailyActiveWeeklyBoxInfoView:callbackAcceptWeeklyRewardSuccess()
	local tab = self.weeklyRewardTab
	if tab then
		local array = CCArray:create()
		local arrayRet = CCArray:create()
		for i, v in ipairs(tab.award) do
			local value = CCDictionary:create()
			value:setObject(CCBool:create(true), "isWeeklyBox")
			value:setObject(CCString:create(tostring(v.value.itemId)), "id")
			value:setObject(CCString:create(tostring(v.value.rewardAdd)), "rewardAdd")
			value = tolua.cast(value, "cc.Ref")

			local arrdic = CCDictionary:create()
			arrdic:setObject(CCString:create(tostring(v.type)), "type")
			arrdic:setObject(value, "value")
			arrdic = tolua.cast(arrdic, "cc.Ref")

			array:addObject(arrdic)

			--ret
			local valueRet = CCDictionary:create()
			valueRet:setObject(CCString:create(tostring(v.value.itemId)), "itemId")
			valueRet:setObject(CCString:create(tostring(v.value.uuid)), "uuid")
			valueRet:setObject(CCString:create(tostring(v.value.count)), "count")
			arrayRet:addObject(valueRet)
		end
		for i, v in ipairs(tab.randomAward) do
			local value = CCDictionary:create()
			value:setObject(CCBool:create(true), "isWeeklyBox")
			value:setObject(CCBool:create(true), "isImportant")
			value:setObject(CCString:create(tostring(v.value.itemId)), "id")
			value:setObject(CCString:create(tostring(v.value.rewardAdd)), "rewardAdd")
			value = tolua.cast(value, "cc.Ref")

			local arrdic = CCDictionary:create()
			arrdic:setObject(CCString:create(tostring(v.type)), "type")
			arrdic:setObject(value, "value")
			arrdic = tolua.cast(arrdic, "cc.Ref")

			array:addObject(arrdic)

			--ret
			local valueRet = CCDictionary:create()
			valueRet:setObject(CCString:create(tostring(v.value.itemId)), "itemId")
			valueRet:setObject(CCString:create(tostring(v.value.uuid)), "uuid")
			valueRet:setObject(CCString:create(tostring(v.value.count)), "count")
			arrayRet:addObject(valueRet)
		end

		local dict = CCDictionary:create()
		dict:setObject(array, "1")
		dict:setObject(CCBool:create(true), "2")
		PortActController:comFunc("flyReward", dict)

		--ret
		local dictRet = CCDictionary:create()
		dictRet:setObject(arrayRet, "goods")
		GCMRewardController:call("retReward", dictRet)
	end

	self.m_state = STATE_IDLE
	self:initBoxInfo()

end

function NewDailyActiveWeeklyBoxInfoView:onAcceptWeeklyRewardFail(dict)
	self.m_state = STATE_IDLE
	self.m_okBtn:setEnabled(true)
end

function NewDailyActiveWeeklyBoxInfoView:onCloseButtonClick()
	if self.m_state == STATE_IDLE then
		self:doCloseAction()
	end
end

function NewDailyActiveWeeklyBoxInfoView:updateWeeklyReward()
	local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
	local info = weeklyBoxInfo[tonumber(self.m_itemId)]
	local weeklyReward = info:getProperty("weeklyReward")

	if not self.weeklyRewardNode then
		self.weeklyRewardNode = {}
	end
	local size = self.m_iconListNode:getContentSize()
	for i = 1, 10 do
		if self.weeklyRewardNode[i] then
			self.weeklyRewardNode[i]:removeFromParent()
		end
		local dict = nil
		if i <= weeklyReward:count() then
			dict = weeklyReward:objectAtIndex(i - 1)
		end
		self.weeklyRewardNode[i] = Drequire("game.NewDailyActive.NewDailyActiveWeeklyBoxInfoCell"):create(dict)

		local x = math.fmod((i - 1), 5) * size.width / 5
		local y = (1 - math.modf((i - 1) / 5)) * size.height / 2
		self.weeklyRewardNode[i]:setPosition(cc.p(x, y))

		self.m_iconListNode:addChild(self.weeklyRewardNode[i])
	end
end

function NewDailyActiveWeeklyBoxInfoView:onStatusCardBuy()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
	PopupViewController:call("removePopupView", self)
end

return NewDailyActiveWeeklyBoxInfoView