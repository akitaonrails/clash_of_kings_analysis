
local NewDailyActiveBoxTips2025 = class("NewDailyActiveBoxTips2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveBoxTips2025.__index = NewDailyActiveBoxTips2025

local NewDailyActiveBoxTipsCell = class("NewDailyActiveBoxTipsCell",
	function() 
		return cc.Layer:create() 
	end
)
NewDailyActiveBoxTipsCell.__index = NewDailyActiveBoxTipsCell

function NewDailyActiveBoxTips2025:create(itemId,index)
	local view = NewDailyActiveBoxTips2025.new()
	if view:initView(itemId,index) then
		return view
	end
end

function NewDailyActiveBoxTips2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveBoxTips2025:initView(point,index)
	if self:init(true, 0) == false then
		print("init error")
    	return false
	end
	self.m_point = point
	self.m_index = index
	self.scheduleCount = 0
	CCLoadSprite:call("doResourceByCommonIndex", 502, true)
	
	self:setHDPanelFlag(true)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "DailyActiveBoxTipV2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	local winSize = cc.Director:sharedDirector():getIFWinSize()
	self:setContentSize(winSize)
	local extH = self:getExtendHeight()
	if not CCCommonUtilsForLua:isIosAndroidPad() then
		self.m_mainNode:setPositionY(self.m_mainNode:getPositionY()+extH*0.5)
		self.m_touchNode:setPositionY(self.m_mainNode:getPositionY()+extH*0.5)
	end
	self:initBoxInfo()
	
	local listSize = self.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(listSize)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_listNode:addChild(self.m_tableView)
		
    registerNodeEventHandler(self)
	registerTouchHandler(self)
    self:setTouchEnabled(true)
	return true
end

function NewDailyActiveBoxTips2025:initBoxInfo()
	local boxInfo = self.ctrl.m_boxInfo
	local info = boxInfo[self.m_index]
	self.m_congratuTTF:setString(_lang("107502"))
	CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("2000214"))
	self.m_titleLabel:setString(_lang_1("133267", CC_ITOA(self.m_index)))
	self.m_tipsLabel:setString(_lang("106209"))
	self.m_tips1Label:setString(_lang("106210"))
	local score  = self.ctrl.m_activePoints
	local scoreVec = {}
	for key, value in pairs(boxInfo or {}) do
		table.insert(scoreVec, key)
	end
	table.sort(scoreVec, function(a, b) 
		if type(a) == "number" and type(b) == "number" then
			return a < b
		end
	end)
	local width = 500
	if #scoreVec == 8 then
		if self.m_index == 8 then
			for i = 1, 6 do
				self['m_point'..i]:setString(CC_ITOA(scoreVec[i+1]))
			end
		elseif scoreVec[4] ~= nil and score > scoreVec[4] and self.m_index >= 5 then
			for i = 1, 6 do
				self['m_point'..i]:setString(CC_ITOA(scoreVec[i+1]))
			end
			width = (self.m_index - 3) * 110 + (score - scoreVec[self.m_index - 1]) * 110 / (scoreVec[self.m_index] - scoreVec[self.m_index - 1])
		elseif self.m_index >= 1 then
			self.m_point1:setString(CC_ITOA(0))
			for i = 2, 6 do
				self['m_point'..i]:setString(CC_ITOA(scoreVec[i-1]))
			end
			width = self.m_index * 110 + (score - scoreVec[self.m_index]) * 110 / (scoreVec[self.m_index+1] - scoreVec[self.m_index])
		end
	end
	self.m_progress:setPreferredSize(CCSize(width, self.m_progress:getContentSize().height))
    self:addParticle()
    self.m_data = info.reward or {}
end

function NewDailyActiveBoxTips2025:addParticle()
	for i = 1, 3 do
		local resName = string.format("DailyActivity_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			self.m_particleNode1:addChild(particle)
			particle:setAutoRemoveOnFinish(true)
		end
	end
	for i = 4, 6 do
		local resName = string.format("DailyActivity_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			self.m_particleNode2:addChild(particle)
			particle:setAutoRemoveOnFinish(true)
		end
	end
	self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:playGiftAnim() end, 0.2, false)
    SoundController:call("sharedSound"):call("playEffects", Music_Daily_Effect)
end

function NewDailyActiveBoxTips2025:playGiftAnim(dt)
	local newBatch = ParticleController:call("createParticleBatch")
	for i = 1, 4 do
		local path = string.format("Fireworks_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		newBatch:addChild(particle)
	end

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local x = math.random(1, 65535) % winSize.width
	local y = math.random(1, 65535) % winSize.height

	newBatch:setPosition(ccp(x, y))
	self:addChild(newBatch)

	self.scheduleCount = self.scheduleCount + 1
	if self.scheduleCount == 5 then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end

function NewDailyActiveBoxTips2025:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_BOX_INIT_2025')
	local function callback2(pObj) self:onCloseButtonClick(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "DailyActiveBoxTips2025Close")
end

function NewDailyActiveBoxTips2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_BOX_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DailyActiveBoxTips2025Close')
end

function NewDailyActiveBoxTips2025:reloadData()
	self:initBoxInfo()
    self.m_tableView:reloadData()
end

function NewDailyActiveBoxTips2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveBoxTips2025:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y)) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		PopupViewController:call("removePopupView", self)
	end
end

function NewDailyActiveBoxTips2025:cellSizeForTable(tab, idx)
	return 530, 100
end

function NewDailyActiveBoxTips2025:tableCellAtIndex(tab, idx)
	local luaIdx = idx + 1
	if luaIdx > #self.m_data then return end

	local cellData = self.m_data[luaIdx]
	local cell = tab:dequeueCell()
	if cell then
		local node = cell:getChildByTag(999)
		if node then node:setData(cellData) end
	else
		local node = NewDailyActiveBoxTipsCell:create(cellData)
		node:setTag(999)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function NewDailyActiveBoxTips2025:numberOfCellsInTableView(tab)
	return #self.m_data
end

function NewDailyActiveBoxTips2025:onCloseButtonClick()
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveBoxTips2025:onOkClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	onFireEvent("open_DailyActiveView")
	PopupViewController:call("removePopupView", self)
end

----------------- NewDailyActiveBoxTipsCell start -----------------
function NewDailyActiveBoxTipsCell:create(itemData)
	local node = NewDailyActiveBoxTipsCell.new()
	if node:initNode(itemData) then
		return node
	end
end

function NewDailyActiveBoxTipsCell:initNode(itemData)
	local ccbUri = "BoxInfoCell_v2.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(itemData)
	return true
end

function NewDailyActiveBoxTipsCell:setData(itemData)
	self.m_cellInfo = itemData
	self.m_itemId = itemData.id
	local itemType = tonumber(itemData.type)
	local icon = ""
    local toolBgIcon = ""
	local num = "X"
	local value = itemData.value
    if itemType == RewardTypeConfig.R_GOODS then
        local itemId = value.id
		local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
		if toolInfo then
			icon = toolInfo:getProperty("icon")..".png"
			self.m_infoTTF:setString(toolInfo:call("getName"))
			num = num..CC_CMDITOA(value.num)
			toolBgIcon = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo.color)
		end
    else
        num = num..CC_CMDITOA(value)
        icon = RewardController:call("getPicByType", itemType, 0)
		toolBgIcon =  CCCommonUtilsForLua:call("getToolBgByColor", 4)
		self.m_infoTTF:setString(RewardController:call("getInstance"):call("getNameByType", itemType))
	end
	local spriteframe = CCLoadSprite:call("loadResource", icon)
    self.m_icon:setDisplayFrame(spriteframe)
    self.m_colorBg:setDisplayFrame(CCLoadSprite:call("loadResource", toolBgIcon))
    self.m_numTTF:setString(num)
end
----------------- NewDailyActiveBoxTipsCell end -----------------

return NewDailyActiveBoxTips2025