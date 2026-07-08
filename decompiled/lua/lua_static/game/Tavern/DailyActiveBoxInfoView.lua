local Music_Daily_Effect = "daily_active_effect" --活跃度音效
local DAILYQEUST_BOX_INIT = "DAILYQEUST_BOX_INIT"

local DailyActiveBoxInfoView = class("DailyActiveBoxInfoView",
	function() 
		return PopupBaseView:create() 
	end
)
DailyActiveBoxInfoView.__index = DailyActiveBoxInfoView

function DailyActiveBoxInfoView:create(itemId, index)
	local view = DailyActiveBoxInfoView.new()
	if (view:initView(itemId, index)) then
		return view
	end
end

function DailyActiveBoxInfoView:initView(itemId, index)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DailyActiveBoxInfoView_v2.ccbi"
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

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		local extH = self:getExtendHeight()
		self.ipadlike = CCCommonUtilsForLua:isIosAndroidPad()
		if (not self.ipadlike) then
			self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() + extH / 2)
		end

		self.m_itemId = itemId
		self.m_index = index
		self:initBoxInfo()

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

		return true
	end

	return false
end

function DailyActiveBoxInfoView:initBoxInfo()
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	self.m_titleTTF:setVisible(true)
	self.m_congratureNode:setVisible(false)
	self.scheduleCount = 0

	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		self.m_titleTTF:setVisible(false)
		self.m_congratuTTF:setString(getLang("107502"))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("137403"))
		self.m_congratureNode:setVisible(true)
		self:addParticle()
	elseif (state == BOX_UN_COMPLETE) then
		self.m_titleTTF:setString(getLang("133267", tostring(self.m_index)))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("137403"))
		self.m_okBtn:setEnabled(false)
	elseif (state == BOX_GET_REWARD) then
		self.m_titleTTF:setString(getLang("133267", tostring(self.m_index)))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("101312"))
		self.m_okBtn:setEnabled(false)
	end

	self.m_data = info:getProperty("reward")

	-- 如果GreenServerBp2026未开启，屏蔽type=48且activityId=57771的奖励
	-- 注意：m_data是缓存引用，必须创建副本，避免污染原始数据
	if self.m_filterRewardData then
		self.m_filterRewardData:release()
		self.m_filterRewardData = nil
	end
	local bpController = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()
	if self.m_data and not bpController:checkOpen() then
		local newArr = CCArray:create()
		for i = 0, self.m_data:count() - 1 do
			local dict = self.m_data:objectAtIndex(i)
			local data = dictToLuaTable(dict)
			local itemType = data and tostring(data.type) or ""
			local actId = ""
			if itemType == "48" and data and data.value then
				actId = tostring(data.value["activityId"] or "")
			end
			if not (itemType == "48" and actId == "57771") then
				newArr:addObject(dict)
			end
		end
		newArr:retain()
		self.m_filterRewardData = newArr
		self.m_data = newArr
	end
end

function DailyActiveBoxInfoView:onOkClick(pSender, pCCControlEvent)
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		DailyActiveController:call("getBoxReward", self.m_itemId)
	end
	self:doCloseAction()
end

function DailyActiveBoxInfoView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function DailyActiveBoxInfoView:addParticle()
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

	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
	self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:playGiftAnim() end, 0.2, false)
	SoundController:call("sharedSound"):call("playEffects", Music_Daily_Effect)
end

function DailyActiveBoxInfoView:playGiftAnim(dt)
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

function DailyActiveBoxInfoView:reloadData(pObj)
	self:initBoxInfo()
	self.m_tableView:reloadData()
end

function DailyActiveBoxInfoView:cellSizeForTable(tab, idx)
	return 530, 100
end

function DailyActiveBoxInfoView:tableCellAtIndex(tab, idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = tab:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(dict) end
	else
		require("game.quest.QuestRewardInfoView")
		local node = QuestRewardInfoCell:create(dict)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function DailyActiveBoxInfoView:numberOfCellsInTableView(tab)
	--MyPrint("DailyActiveBoxInfoView numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function DailyActiveBoxInfoView:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_BOX_INIT)
end

function DailyActiveBoxInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
	if self.m_filterRewardData then
		self.m_filterRewardData:release()
		self.m_filterRewardData = nil
	end
end

function DailyActiveBoxInfoView:onCleanup()
	-- body
end

function DailyActiveBoxInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function DailyActiveBoxInfoView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

return DailyActiveBoxInfoView