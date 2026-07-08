local GuideKey = ""
local OFFSETX = 30

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local NewDailyActiveView2025 = class("NewDailyActiveView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveView2025.__index = NewDailyActiveView2025

local NewDailyActiveCell = class("NewDailyActiveCell",
	function() 
		return cc.Layer:create() 
	end
)
NewDailyActiveCell.__index = NewDailyActiveCell

DailyActiveBoxInfoCellOwner = DailyActiveBoxInfoCellOwner or {}
ccb["DailyActiveBoxInfoCellOwner"] = DailyActiveBoxInfoCellOwner

local NewDailyActiveBoxCell = class("NewDailyActiveBoxCell",
	function() 
		return cc.Node:create() 
	end
)
NewDailyActiveBoxCell.__index = NewDailyActiveBoxCell

local activeView
function NewDailyActiveView2025:create(viewSize)
	activeView = NewDailyActiveView2025.new()
	if activeView:initView(viewSize) then return activeView end
end

function NewDailyActiveView2025:initView(viewSize)
	self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()

	if self:init(true, 0) then
		self:call("setViewSwallowTouch", false)
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)
		CCLoadSprite:call("doResourceByCommonIndex", 101, true)
		CCLoadSprite:call("loadDynamicResourceByName", "goods")
		CCLoadSprite:call("loadDynamicResourceByName", "DailyActive_face")

		self.m_rewardWidth = 0

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveViewV2.ccbi"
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
	    local nodeSize = node:getContentSize()
	    self:setContentSize(nodeSize)

	    self.m_boxTab = {}
		-- 特权周卡
		if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
			self.m_statusCard:setVisible(true)
			self.m_listNode:setContentSize(cc.size(nodeSize.width, viewSize.height - 450))
		else
			self.m_statusCard:setVisible(false)
			self.m_completeButton:setPositionY(self.m_completeButton:getPositionY() + 50)
			self.m_line:setPositionY(self.m_line:getPositionY() + 50)
			self.m_listNode:setPositionY(self.m_listNode:getPositionY() + 50)
			self.m_listNode:setContentSize(cc.size(nodeSize.width, viewSize.height - 450 + 50))
		end

		local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DAILY_ACTIVE)
		if effctValue <= 0 then
			local fixPosY = 0
			self.m_completeButton:setPositionY(self.m_completeButton:getPositionY() + fixPosY)
			self.m_line:setPositionY(self.m_line:getPositionY() + fixPosY)
			self.m_listNode:setPositionY(self.m_listNode:getPositionY() + fixPosY)
			self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + fixPosY))
		end
	    
		local scale = 1
		local listNodeSize = self.m_listNode:getContentSize()
	    local newNodeSize = CCSizeMake(listNodeSize.width, listNodeSize.height/scale)
	    self.m_listNode:setContentSize(newNodeSize)

	    self:onGameTick(0)

	    self.m_numTTF0:setString(getLang("4249102"))
	    local activePoints = self.ctrl.m_activePoints
	    self.m_numTTF1:setString(tostring(activePoints))
	    if (CCCommonUtilsForLua:call("isFlip") == false) then
	    	local labelX     = self.m_numTTF0:getPositionX()
	    	local labelWidth = self.m_numTTF0:getContentSize().width
	    	local scaleX     = self.m_numTTF0:getScaleX()
	    	self.m_numTTF1:setPositionX(labelX + labelWidth * scaleX + 10)
	    end

	    self.m_pointLabel:setString(getLang("4249101"))
	    self.m_pointNumLabel:setString(tostring(self.ctrl.m_weeklyActivePoints))
	    if (CCCommonUtilsForLua:call("isFlip") == false) then
	    	local labelX     = self.m_pointLabel:getPositionX()
	    	local labelWidth = self.m_pointLabel:getContentSize().width
	    	local scaleX     = self.m_pointLabel:getScaleX()
	    	self.m_pointNumLabel:setPositionX(labelX + labelWidth * scaleX + 10)
	    end

		self:initWeeklyBoxInfo()
		CCCommonUtilsForLua:setButtonTitle(self.m_completeButton, getLang("4249104"))

	    local delegate = {}
	    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	    self.m_tableView = require("game.utility.TableViewMultiCol").new(newNodeSize)
	    self.m_tableView:setDelegate(delegate)
	   	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_listNode:addChild(self.m_tableView)

		local scrollSize = self.m_scrollNode:getContentSize()
		self.m_scrollView = cc.ScrollView:create()
		self.m_scrollView:setViewSize(CCSizeMake(scrollSize.width, scrollSize.height + 100))
		self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.m_scrollView:setAnchorPoint(ccp(0, 0))
		self.m_scrollView:setDelegate()
		self.m_scrollNode:addChild(self.m_scrollView)

		local function scrollViewDidScroll(view) self:scrollViewDidScroll(view) end
	    self.m_scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

	    self.m_flyArrow = CCLoadSprite:call("createSprite", "UI_hand.png")
	    self.m_flyArrow:setAnchorPoint(ccp(0, 0))
	    self.m_flyArrow:setRotation(90)
	    self.m_flyArrow:setVisible(false)
	    self.m_handNode:addChild(self.m_flyArrow)

	    self.ipadlike = CCCommonUtilsForLua:isIosAndroidPad()

	    -- if self.ctrl.m_hasInit then
	    -- 	self:reloadData()
	    -- else
	    -- 	self:updateWeeklyBoxInfo()
	    -- 	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)
	    -- 	self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))
	    -- 	self.m_waitInterface:setPosition(ccp(newNodeSize.width / 2, newNodeSize.height / 2))
		-- 	self.ctrl:reqData()
	    -- end
		
		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)
		self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))
		self.m_waitInterface:setPosition(ccp(newNodeSize.width / 2, newNodeSize.height / 2))
		self.ctrl:reqData()

	    local boxNum = self.ctrl:getHaveGetBoxNum()
	    local enable = CCCommonUtilsForLua:call("isTestPlatformAndServer", "Guide_DailyActive")

	    local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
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

		-- addTestColor(self, 255, 0, 0)
		local selfSize = self:getContentSize()
		-- self:setPositionY( viewSize.height - selfSize.height)
		self:setPositionY(viewSize.height)

		-- self = tolua.cast(self, "PopupBaseView")
		-- self:call("removeModelLayer")
	    return true
	end

	return false
end

function NewDailyActiveView2025:getGuideNode(key)
	if (key == "DailyActive_guide1" and self.m_guide1Node) then
		GuideKey = key
		return self.m_guide1Node
	elseif (key == "DailyActive_guide2" and self.m_listNode) then
		GuideKey = key
		return self.m_listNode
	end
end

function NewDailyActiveView2025:reloadData(pObj)
	if self.m_waitInterface ~= nil then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self.m_isBack = false
	self.m_pointArray = {}
	self.m_data = self.ctrl:getSortItemArr()

	self:reInitBoxInfo()
	self:updateWeeklyBoxInfo()
	self.m_tableView:setTouchEnabled(true)
	self.m_tableView:reloadData()

	if #self.m_pointArray <= 0 then self:scheduleUpdate() end
end

function NewDailyActiveView2025:reInitBoxInfo(pObj)
	self:addScrollChild()
	self.m_headNode:removeAllChildren()

	local beginColor = cc.c4b(0, 0, 0, 0)
	local endColor = cc.c4b(0, 0, 0, 0)

	for i = 1, 3 do
		local path = string.format("Loading_%d", i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
		elseif (i == 2) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
		else
			beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
		end

		particle:setStartColor(beginColor)
		particle:setEndColor(endColor)
		self.m_headNode:addChild(particle)
	end

	local totalScore = self.ctrl:getTotalPoint()
	local nowScore = self.ctrl.m_preActPoint
	nowScore = (nowScore > totalScore) and totalScore or nowScore
	self.m_hasGoWidth = self:getGoWidth(nowScore)
	self.m_progress:setPreferredSize(CCSizeMake(OFFSETX + self.m_hasGoWidth, self.m_progress:getContentSize().height))

	nowScore = self.ctrl.m_activePoints
	self.ctrl:setPreActPoint(nowScore)
	nowScore = (nowScore > totalScore) and totalScore or nowScore

	self.m_needGoWidth =  self:getGoWidth(nowScore)
	self.m_numTTF1:setString(tostring(self.ctrl.m_activePoints))

	self.m_pointNumLabel:setString(self.ctrl.m_weeklyActivePoints)

	local maxdx = self.m_scrollView:maxContainerOffset().x
	if (self.m_hasGoWidth > 520) then
		self.m_scrollView:setContentOffset(ccp(520 - self.m_hasGoWidth - 115, 0))
	end

	if (self.m_rewardWidth > 0) then
		local offsetX = -1 * self.m_rewardWidth + self.defaultWidth + 50
		offsetX = (offsetX < 0) and offsetX or 0
		self.m_scrollView:setContentOffset(ccp(offsetX, 0))

		local pNodeReward
		local boxInfo = self.ctrl.m_boxInfo

		local i = 0
		for index, value in ipairs4ScatteredT(boxInfo) do
			if value.state == BOX_COMPLETE then
				pNodeReward = self.m_scrollView:getContainer():getChildByTag(i + 1)
			end
			i = i + 1
		end

		local handX = 0
		if (pNodeReward == nil) then
			handX = self.m_rewardWidth + offsetX
		else
			local pos = pNodeReward:getParent():convertToWorldSpace(ccp(pNodeReward:getPosition()))
			pos = self.m_flyArrow:getParent():convertToNodeSpace(pos)
			handX = pos.x
			if (CCCommonUtilsForLua:call("isFlip")) then handX = handX - self.defaultWidth / 2 end
		end 

		self:onShowHand(handX)
	end

	local x = self.m_progress:getPreferredSize().width - OFFSETX
	self.m_headNode:setPositionX(x)

	self:unscheduleUpdate()
	self.m_scrollView:setTouchEnabled(false)
end

function NewDailyActiveView2025:getGoWidth(nowScore)
	local goWidth = 0.0
	local boxMap = self.ctrl.m_boxInfo

	local i = 0
	local perKey = 0
	local maxPosX = 0
	local minPosX = 0
	local maxPoint = 0
	for index, value in ipairs4ScatteredT(boxMap) do
		local point = tonumber(value.point)
		if nowScore <= point then
			maxPoint = point
			maxPosX = self.m_posMap[index]
			break
		end
		perKey = index
	end

	minPosX = (perKey == 0) and 0 or self.m_posMap[perKey]
	local minPoint = (perKey == 0) and 0 or tonumber(boxMap[perKey].point)
	local offSexX = (nowScore == 0) and 0 or OFFSETX
	goWidth = ((nowScore - minPoint) / (maxPoint - minPoint)) * (maxPosX - minPosX) + minPosX + offSexX
	return goWidth
end

function NewDailyActiveView2025:addScrollChild()
	for i = 1, #self.m_boxTab do
		if self.m_boxTab[i] then
			self.m_boxTab[i]:removeFromParent()
		end
	end
	self.m_boxTab = {}
	self.m_posMap = {}
	self.m_progress:retain()
	self.m_headNode:retain()
	self.m_progress:removeFromParent()
	self.m_headNode:removeFromParent()
	if false and self.ipadlike then self.m_progress:setPosition(ccp(-OFFSETX, 60))
	else self.m_progress:setPosition(ccp(-OFFSETX, 30)) end

	if (self.ipadlike) then
		self.m_headNode:setPosition(ccp(0, 38))
	else
		self.m_headNode:setPosition(ccp(0, 38))
	end
	self.m_scrollView:addChild(self.m_progress)
	self.m_scrollView:addChild(self.m_headNode)

	local cell0 = NewDailyActiveBoxCell:create("")
	cell0:setPositionX(-23)
	if false and self.ipadlike then cell0:setPositionX(-48) end
	self.m_scrollView:addChild(cell0)
	self.m_boxTab[#self.m_boxTab + 1] = cell0

	self.defaultWidth = 112
	if false and self.ipadlike then self.defaultWidth = 224 end
	local i = 0
	local posX = 0
	local rewardPro = 0
	local progressWidth = 0
	local isHaveReward = false

	for index, value in pairs(self.ctrl.m_boxInfo) do
		local sprType = 0
		local mainCityLv = FunBuildController:call("getMainCityLv")
		if mainCityLv >= 20 then
			if i == 3 then
				sprType = 1
			elseif i == 7 then
				sprType = 2
			end
		end
		local cell = NewDailyActiveBoxCell:create(value, sprType, index)
		cell:setTag(i + 1)
		self.m_scrollView:addChild(cell)
		self.m_boxTab[#self.m_boxTab + 1] = cell

		posX = self.defaultWidth * i + 60
		if (false and self.ipadlike) then
			posX = self.defaultWidth * i + 120
		end

		cell:setPositionX(posX)
		self.m_posMap[index] = posX
		progressWidth = progressWidth + self.defaultWidth
		i = i + 1

		local state = value.state
		if (state == BOX_COMPLETE or state == BOX_GET_REWARD) then
			if (not isHaveReward) then
				rewardPro = rewardPro + self.defaultWidth
			end

			if (state == BOX_COMPLETE) then
				self.m_rewardWidth = rewardPro
				isHaveReward = true
			end
		end
	end

	self.m_progress:release()
	self.m_headNode:release()
	if self.ipadlike then
		progressWidth = progressWidth + 230
	else
		progressWidth = progressWidth + 115
	end

	local size = self.m_scrollView:getContentSize()
	self.m_scrollView:setContentSize(CCSizeMake(progressWidth, size.height))
end

function NewDailyActiveView2025:update(dt)
	self.m_hasGoWidth = self.m_hasGoWidth + dt * 60
	if (self.m_hasGoWidth >= self.m_needGoWidth) then
		self.m_hasGoWidth = self.m_needGoWidth
		self:unscheduleUpdate()
		self.m_scrollView:setTouchEnabled(true)
	end

	if (self.m_needGoWidth > 520 and self.m_hasGoWidth > 260) then
		if (self.m_rewardWidth <= 0) then
			self.m_scrollView:setContentOffset(ccp(self.m_scrollView:getContentOffset().x - dt * 60, 0))
		end
	end

	local x = self.m_progress:getPreferredSize().width - OFFSETX
	self.m_headNode:setPositionX(x)
	self.m_progress:setPreferredSize(CCSizeMake(self.m_hasGoWidth + OFFSETX, self.m_progress:getContentSize().height))
end

function NewDailyActiveView2025:onGameTick(dt)
	local timeStamp = GlobalData:call("getTimeStamp")
	local tomorrowTime = self.ctrl.m_tomorrowTime
	if tomorrowTime <= timeStamp then
		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)
		self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))
		local listSize = self.m_listNode:getContentSize()
		self.m_waitInterface:setPosition(ccp(listSize.width / 2, listSize.height / 2))

		self.ctrl:resetAllData()
	else
		local tomorrow_time = GlobalData:call("shared"):getProperty("tomorrow_time")
		local lastTime = tomorrow_time - timeStamp
		self.m_titleTTF0:setString(getLang("4249103", CC_SECTOA(lastTime)))
	end
	local nextWeekTime = self.ctrl.m_nextWeekTime
	if nextWeekTime > timeStamp then
		local lastTime = nextWeekTime / 1000 - timeStamp
		self.m_timeLabel:setString(getLang("4249103", CC_SECTOA(lastTime)))
	end
end

function NewDailyActiveView2025:cellCallBack()
	if (self.m_isBack) then return end
	self.m_isBack = true

	local count = #self.m_pointArray
	for i = 1, count do
		local point = self.m_pointArray[i]
		self:playParticle(point)
	end
	self:scheduleUpdate()
end

function NewDailyActiveView2025:playParticle(p)
	local startP = self.m_particleNode:convertToNodeSpace(p)
	local endP = ccp(self.m_headNode:getPosition())
	endP.x = OFFSETX + self.m_hasGoWidth
	endP = self.m_headNode:getParent():convertToWorldSpace(endP)
	endp = self.m_particleNode:convertToNodeSpace(endP)

	local prefix = "Collection_expF_"
	local count = 3
	for i = 1, count do
		local path = prefix .. tostring(i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			particle:setStartColor(cc.c4b(1.0, 0.77, 0, 1.0))
			particle:setEndColor(cc.c4b(0, 0, 0, 0))
			particle:setPositionType(1)
		elseif (i == 2) then
			particle:setStartColor(cc.c4b(1.0, 0.55, 0, 1.0))
			particle:setEndColor(cc.c4b(1, 0.96, 0.5, 0))
			particle:setPositionType(0)
		elseif (i == 3) then
			particle:setStartColor(cc.c4b(1.0, 0.9, 0, 1.0))
			particle:setEndColor(cc.c4b(0, 0, 0, 0))
			particle:setPositionType(1)
		end
		particle:setPosition(startP)
		self.m_particleNode:addChild(particle)

		local function callback() self:particleBack(particle) end
		local func = cc.CallFunc:create(callback)
		local moveTo = cc.MoveTo:create(2.5, endP)
		local easeExponentialIn = cc.EaseExponentialOut:create(moveTo)
		local delT = cc.DelayTime:create(0.5)
		local fadeOut = cc.FadeOut:create(0.2)

		local seqFadeOut = cc.Sequence:create(delT, fadeOut)
		local spawn = cc.Spawn:create(easeExponentialIn, seqFadeOut)
		particle:runAction(cc.Sequence:create(spawn, func))
	end
end

function NewDailyActiveView2025:particleBack(pObj)
	if pObj then pObj:removeFromParent() end
	local count = self.m_particleNode:getChildrenCount()
	if (count == 0) then
		local itemInfo = self.ctrl.m_itemInfo
		for k, v in pairs(itemInfo) do
			self.ctrl:updateItemInfo(v.id, {isNew=false})
		end
		self.m_data = self.ctrl:getSortItemArr()
		self.m_tableView:reloadData()
	end
end

function NewDailyActiveView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveView2025:onTouchEnded(x, y)
	if (GuideKey == "DailyActive_guide1" and self.m_guide1Node and isTouchInside(self.m_guide1Node, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide1"))
	elseif (GuideKey == "DailyActive_guide2" and self.m_listNode and isTouchInside(self.m_listNode, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide2"))
	elseif isTouchInside(self.m_boxCloseSprite[1], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[1], x, y) then
		self:openWeeklyBoxInfoView(1)
	elseif isTouchInside(self.m_boxCloseSprite[2], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[2], x, y) then
		self:openWeeklyBoxInfoView(2)
	elseif isTouchInside(self.m_boxCloseSprite[3], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[3], x, y) then
		self:openWeeklyBoxInfoView(3)
	end
end

function NewDailyActiveView2025:openWeeklyBoxInfoView(idx)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_weeklyBoxId[idx] ~= "" then
		local boxInfoView = Drequire("game.NewDailyActive2025.NewDailyActiveWeeklyBoxInfoView2025"):create(self.m_weeklyBoxId[idx], idx)
		PopupViewController:call("addPopupView", boxInfoView)
	end
end

function NewDailyActiveView2025:scrollViewDidScroll(view)
	local maxdx = self.m_scrollView:maxContainerOffset().x
	local dx = self.m_scrollView:getContentOffset().x
	if (dx > maxdx) then self.m_scrollView:setContentOffset(ccp(maxdx, 0)) end
end

function NewDailyActiveView2025:gridAtIndex(tab, idx)
	local luaIdx = idx + 1
	if luaIdx > #self.m_data then return end
	local cell = tab:dequeueGrid()
	local itemId = self.m_data[luaIdx].id
	local itemInfo = self.ctrl.m_itemInfo[itemId]

	if itemInfo.isNew then
		local x = 208 * (idx % 3)
		local y = 309 * (idx / 3)
		local p = ccp(x - 238, -70 - y)
		p = self.m_subNode:convertToWorldSpace(p)
		self.m_pointArray[#self.m_pointArray + 1] = p
	end

	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(itemInfo) end
	else
	 	local node = NewDailyActiveCell:create(itemInfo)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		if self.ipadlike then
			node:setScale(1 / 2.4)
			node:setPositionX(-105)
			node:setPositionY(-130)
		end
		node.newParentNode = self.m_listNode
		cell:addChild(node)
	end

	if itemInfo.isNew then
		self.ctrl:updateItemInfo(itemInfo.id, {isNew=false})
	end

	return cell
end

function NewDailyActiveView2025:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /3 + (cellNum % 3 == 0 and 0 or 1))
end

function NewDailyActiveView2025:numberOfGridsInCell(tab)
	return 3
end

function NewDailyActiveView2025:gridSizeForTable(tab)
	if self.ipadlike then
		return 210, 250
	else
		return 210, 260
	end
end

function NewDailyActiveView2025:onEnter()
	if self.tickSchedule then
		unscheduleLuaScriptFunc(self.tickSchedule)
		self.tickSchedule = nil
	end
	self.tickSchedule = scheduleLuaScriptFunc(self, self.onGameTick)
	
	local function callback1(pObj) self:reloadData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_INIT_2025')
	self:setTitleName(getLang("133104"))

	local function callback2(pObj) 
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDailyActive2025"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, 'DAILYQEUST_BOX_INIT_2025')        

	local function callback3(pObj)
		self:updateWeeklyBoxInfo(pObj)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDailyActive2025"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
	end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, 'DAILYQEUST_WEEKLY_BOX_INIT_2025')

	self:UpdateStatusCard()
	CCSafeNotificationCenter:registerScriptObserver(self, self:registerHandler(self.UpdateStatusCard), 'MSG_STATUS_PUSH')

end

function NewDailyActiveView2025:UpdateStatusCard()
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
end

function NewDailyActiveView2025:onExit()
	if self.tickSchedule then
		unscheduleLuaScriptFunc(self.tickSchedule)
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_BOX_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_WEEKLY_BOX_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_STATUS_PUSH')
	self:unscheduleUpdate()
end

function NewDailyActiveView2025:onCleanup()
	self:unscheduleUpdate()
	activeView = nil
end

function NewDailyActiveView2025:scheduleUpdate()
	if self.entry then self:unscheduleUpdate() end
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function NewDailyActiveView2025:unscheduleUpdate()
	if self.entry then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry) end
	self.entry = nil
end

function NewDailyActiveView2025:onShowHand(posX)
	self.m_flyArrow:setPosition(ccp(posX, 0))
	self.m_flyArrow:setVisible(true)

	local moveBy = cc.MoveBy:create(0.5, ccp(20, -30))
	local moveRBy = cc.MoveBy:create(0.5, ccp(-20, 30))
	local fadeAction = cc.Sequence:create(moveBy, moveRBy)
	local fadeForever = cc.RepeatForever:create(fadeAction)
	self.m_flyArrow:runAction(fadeForever)

	local node = cc.Node:create()
	self:addChild(node)
	performWithDelay(node, function() self:hideFlyArrow() end, 5.0)
end

function NewDailyActiveView2025:hideFlyArrow(dt)
	self.m_flyArrow:setVisible(false)
	self.m_flyArrow:stopAllActions()
end

-- NewDailyActive

function NewDailyActiveView2025:onCompleteButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyView2025"):create()
	PopupViewController:call("addPopupView", view)
end

function NewDailyActiveView2025:initWeeklyBoxInfo()
	self.m_weeklyBoxId = {"", "", ""}
	self.m_weeklyBoxState = {0, 0, 0}

	self.m_boxCloseSprite = {}
	self.m_boxOpenSprite = {}
	self.m_parNode = {}
	self.m_par2Node = {}

	self.m_boxCloseSprite[1] = self.m_boxCloseSprite1
	self.m_boxCloseSprite[2] = self.m_boxCloseSprite2
	self.m_boxCloseSprite[3] = self.m_boxCloseSprite3

	self.m_boxOpenSprite[1] = self.m_boxOpenSprite1
	self.m_boxOpenSprite[2] = self.m_boxOpenSprite2
	self.m_boxOpenSprite[3] = self.m_boxOpenSprite3

	self.m_parNode[1] = self.m_parNode1
	self.m_parNode[2] = self.m_parNode2
	self.m_parNode[3] = self.m_parNode3

	self.m_par2Node[1] = self.m_parNode1_2
	self.m_par2Node[2] = self.m_parNode2_2
	self.m_par2Node[3] = self.m_parNode3_2
end

function NewDailyActiveView2025:updateWeeklyBoxInfo(pObj)
	for i = 1, 3 do
		self.m_weeklyBoxId[i] = ""
	end

	local weeklyBoxInfo = self.ctrl.m_weeklyBoxInfo
	local j = 0
	for index, value in ipairs4ScatteredT(weeklyBoxInfo) do
		j = j + 1
		self.m_weeklyBoxId[j] = index
		self.m_weeklyBoxState[j] = value.state
		self['m_lbWeekTarget'..j]:setString(tonumber(value.point))
	end

	self:updateWeeklyBoxUI()

end

function NewDailyActiveView2025:updateWeeklyBoxUI()
	for i = 1, 3 do
		if self.m_weeklyBoxId[i] == "" then
			self.m_boxCloseSprite[i]:setVisible(false)
			self.m_boxOpenSprite[i]:setVisible(false)
			self.m_parNode[i]:setVisible(false)
			self.m_par2Node[i]:setVisible(false)

		else
			if self.m_weeklyBoxState[i] == BOX_GET_REWARD then -- 已领奖
				self.m_boxCloseSprite[i]:setVisible(false)
				self.m_boxOpenSprite[i]:setVisible(true)
				self.m_parNode[i]:setVisible(false)
				self.m_par2Node[i]:setVisible(false)

			elseif self.m_weeklyBoxState[i] == BOX_COMPLETE then -- 已完成
				self.m_boxCloseSprite[i]:setVisible(true)
				CCCommonUtilsForLua:setSpriteGray(self.m_boxCloseSprite[i], false)
				self.m_boxOpenSprite[i]:setVisible(false)
				self.m_parNode[i]:setVisible(true)
				self.m_par2Node[i]:setVisible(true)
				self.m_parNode[i]:removeAllChildren()
				self.m_par2Node[i]:removeAllChildren()
				if i == 1 then
					local particle = ParticleController:call("createParticle", "richangfulibaoxiang1fx")
					if particle then 
						self.m_parNode[i]:addChild(particle)
					end
				elseif i == 2 then
					for index = 1, 2 do
						local particle = ParticleController:call("createParticle", "richangfulibaoxiang2fx" .. index)
						if particle then 
							self.m_parNode[i]:addChild(particle)
						end
					end
				elseif i == 3 then
					for index = 1, 2 do
						local particle = ParticleController:call("createParticle", "richangfulibaoxiang3fx" .. index)
						if particle then 
							self.m_parNode[i]:addChild(particle)
						end
					end
					local particle = ParticleController:call("createParticle", "richangfulibaoxiang3_star")
					if particle then 
						self.m_par2Node[i]:addChild(particle)
					end
				end

			else -- 未完成
				self.m_boxCloseSprite[i]:setVisible(true)
				-- CCCommonUtilsForLua:setSpriteGray(self.m_boxCloseSprite[i], true)
				self.m_boxOpenSprite[i]:setVisible(false)
				self.m_parNode[i]:setVisible(false)
				self.m_par2Node[i]:setVisible(false)

			end
		end
	end
end

function NewDailyActiveView2025:onStatusCardBuy()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
end

--CLASS NewDailyActiveCell 任务cell
function NewDailyActiveCell:create(itemInfo)
	local node = NewDailyActiveCell.new()
	if node:initNode(itemInfo) then
		return node
	end
end

function NewDailyActiveCell:initNode(itemInfo)
	local ccbUri = "NewDailyActiveCellV2.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(itemInfo)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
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
	return true
end

function NewDailyActiveCell:setData(itemInfo)
	self.m_cellInfo = itemInfo
	self.m_itemId = itemInfo.id

	self.m_titleTTF:setString(getLang(itemInfo.name))
	self.m_titleTTF:setSystemFontSize(20)

	--跑马灯不用防爆框。
	local fh = self.m_titleTTF:getContentSize().height
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		if (fh > 110) then 
			self.m_titleTTF:setSystemFontSize(16)
		elseif (fh > 165) then
			self.m_titleTTF:setSystemFontSize(12)
		end
	else
		if (fh > 60) then 
			self.m_titleTTF:setSystemFontSize(16)
		elseif(fh > 90) then
			self.m_titleTTF:setSystemFontSize(12)
		end
		
	end
	local point = atoi(itemInfo.point)
	local levelStr = "+" .. point
	self.m_levelTTF:setString(levelStr)

	local times = itemInfo.times
	local totalTimes = itemInfo.totalTimes
	local per = times / totalTimes
	per = per > 1 and 1 or per

	local num = string.format("%.0f", per * 100) .. "%"
	self.m_numTTF:setString(tostring(times * point) .. '/' .. tostring(totalTimes * point))
	self.m_proLabel:setString(num)
	self.m_proSprite:setScaleX(per)

	self.m_comTTF:setString(getLang("133109"))

	local frame = CCLoadSprite:call("loadResource", itemInfo.icon)
	self.m_icon:setSpriteFrame(frame)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 191, true)
	else
		CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 166, true)
	end
	
	self.m_completeNode:setVisible(false)
	self.m_lockNode:setVisible(false)
	self.m_spineNode:setVisible(false)
	self.m_spineNode:removeAllChildren()
	local unlock = itemInfo.unlock
	local playAni = itemInfo.playAni
	local hasComplete = itemInfo.hasComplete
	local iconColor = hasComplete and cc.c3b(132, 129, 135) or cc.c3b(255, 255, 255)
	self.m_icon:setColor(iconColor)

	CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)
	if unlock or playAni then
		self.m_lockNode:setVisible(true)

		CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, true)
		CCCommonUtilsForLua:setSpriteGray(self.m_icon, true)

		if playAni then
			self.m_lockNode:setVisible(false)
			self.m_spineNode:setVisible(true)
			self.ctrl:updateItemInfo(itemInfo.id, {playAni=false})
			local n = IFDailyActiveNode:call("create")
			local cb = cc.CallFunc:create( function() self:spineCallBack() end )
			n:call("setSpineState", "", 0, false, cb)
			tolua.cast(n, "cc.Node"):setAnchorPoint(ccp(0.5, 0.5))
			tolua.cast(n, "cc.Node"):setScale(0.85)
			self.m_spineNode:addChild(tolua.cast(n, "cc.Node"))
		else
			local childTable = self.m_lockNode:getChildren()
			for i=1,#childTable do
				local child = childTable[i]
				local sp = tolua.cast(child, "cc.Sprite")	
				if sp then CCCommonUtilsForLua:setSpriteGray(sp, true) end
			end
		end
	elseif hasComplete then
		self.m_completeNode:setVisible(true)
		if (itemInfo.isNew) then self:doAniAction() end
	end
end

function NewDailyActiveCell:doAniAction()
	local originY = 0.0
	local childTable = self.m_completeNode:getChildren()
	local child = childTable[1]
	local rgbaNode = tolua.cast(child, "ccui.Scale9Sprite")
	if (rgbaNode) then
		rgbaNode:setOpacity(0)
		originY = rgbaNode:getPositionY()
		rgbaNode:setPositionY(originY + 100)

		local moveBy = cc.MoveBy:create(1.0, ccp(0, -100))
		local fadeIn = cc.FadeIn:create(1.0)
		local spa = cc.Spawn:create(moveBy, fadeIn)
		local func = cc.CallFunc:create(function() self:aniComplete() end)
		local seq = cc.Sequence:create(spa, func)
		rgbaNode:runAction(seq)
	end
end

function NewDailyActiveCell:aniComplete()
	if activeView then
		activeView:cellCallBack()
	end
end

function NewDailyActiveCell:spineCallBack()
	CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)

	self.m_lockNode:setVisible(false)
	self.m_spineNode:setVisible(false)
end

function NewDailyActiveCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function NewDailyActiveCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_bgIcon, x, y)) then
		if (GuideKey == "DailyActive_guide2") then return false end
		self.m_touchPoint = ccp(x, y)
		self.m_ownNode:setScale(0.9)
		return true
	end
	return false
end

function NewDailyActiveCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end

	self.m_ownNode:setScale(1.0)
	
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_bgIcon, x, y)) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		if self.m_cellInfo.unlock then
			local tip = TipsView:call("create", getLang("133108", tostring(self.m_cellInfo.unlockLevel)))
			PopupViewController:call("addPopupView", tip)
		else
			local itemInfoView = Drequire("game.NewDailyActive2025.NewDailyActiveItemInfoView2025"):create(self.m_itemId)
			PopupViewController:call("addPopupView", itemInfoView)
		end
	end
end

--class NewDailyActiveBoxCell
function NewDailyActiveBoxCell:create(cellData, sprType, index)
	local node = NewDailyActiveBoxCell.new()
	if node:initNode(cellData, sprType, index) then
		return node
	end
end

function NewDailyActiveBoxCell:initNode(cellData, sprType, index)
	if not cellData then
		return false
	end
	self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()

	local ccbUri = "NewDailyActiveBoxCellV2.ccbi"
	local proxy = cc.CCBProxy:create()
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
	if self.ipadlike then
		node:setScale(0.5)
	end
	self:setContentSize(node:getContentSize())
	self:setAnchorPoint(ccp(0.5, 0.5))

	self.m_btnTTF:setVisible(false)
	self.m_btnTTF:setString(getLang("133107"))

	self.m_itemId = cellData.id or ""
	self.m_idx = index
	self.m_sprType = sprType or 0
	self.animationManager = ccb["DailyActiveBoxInfoCellOwner"]["mAnimationManager"]
	--self.m_rewardSp:setScale(0.6)
	-- MyPrint("self.m_sprType", self.m_itemId, self.m_sprType)

	if (string.len(self.m_itemId) == 0) then
		self.m_particleNode:setVisible(false)
		self.m_rewardSp:setVisible(false)
		self.m_pointTTF:setString("0")
		self.m_spr:setVisible(false)
	else
		local info = self.ctrl.m_boxInfo[self.m_idx]
		self.m_particleNode:setVisible(true)
		self.m_pointTTF:setString(info.point)
		self.m_spr:setVisible(true)
		self.m_rewardNode:setScale(0.85)
		if (self.m_sprType == 1) then
			local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("item658.png")
			if (ret) then
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item658.png"))
			else
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
			end
			self.m_rewardNode:setScale(1)
		elseif (self.m_sprType == 2) then
			local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("item610.png")
			if (ret) then
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item610.png"))
			else
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
			end
			self.m_rewardNode:setScale(1)
		end
		self:updateInfo()
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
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
	return true
end

function NewDailyActiveBoxCell:updateInfo(pObj)
	self.m_particleNode:removeAllChildren()
	self.m_particleNode2:removeAllChildren()
	self.m_btnTTF:setVisible(false)

	if (string.len(self.m_itemId) == 0) then return end
	local info = self.ctrl.m_boxInfo[self.m_idx]
	self.m_rewardSp:stopAllActions()

	local state = info.state
	if state == BOX_COMPLETE then
		local prefix = "Feedback_"
		local count = 4
		for i = 2, count do
			local particle = ParticleController:call("createParticle", prefix .. i)
			particle:setPositionType(1)
			particle:setScale(0.7)
			self.m_particleNode:addChild(particle)
		end

		local particle2 = ParticleController:call("createParticle", "Feedback_1")
		particle2:setPositionType(1)
		particle2:setScale(0.7)
		self.m_particleNode2:addChild(particle2)
		self.animationManager:runAnimationsForSequenceNamed("Action")
	else
		self.animationManager:runAnimationsForSequenceNamed("Default")
	end

	if state == BOX_GET_REWARD then
		self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "quest_box.png"))		
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_rewardSp:setScale(1.6)
		else
			self.m_rewardSp:setScale(0.8)
		end
	end
	if (state == BOX_COMPLETE or state == BOX_GET_REWARD) then
		CCCommonUtilsForLua:setSpriteGray(self.m_rewardSp, false)
	else
		CCCommonUtilsForLua:setSpriteGray(self.m_rewardSp, true)
	end
end

function NewDailyActiveBoxCell:onTouchBegan(x, y)
	if (isTouchInside(self.m_rewardSp, x, y)) then
		if (GuideKey == "DailyActive_guide1") then
			return false
		end

		self.m_touchPoint = ccp(x, y)

		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_rewardSp:setScale(1.0)
		else
			self.m_rewardSp:setScale(0.5)
		end
		return true
	end

	return false
end

function NewDailyActiveBoxCell:onTouchEnded(x, y)
	if string.isNilOrEmpty(self.m_itemId) then
		return
	end
	local info = self.ctrl.m_boxInfo[self.m_idx]
	local state = info.state
	if (state == BOX_GET_REWARD) then
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_rewardSp:setScale(1.6)
		else
			self.m_rewardSp:setScale(0.8)
		end
	else
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_rewardSp:setScale(1.2)
		else
			self.m_rewardSp:setScale(0.6)
		end
	end

	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if (state == BOX_GET_REWARD) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("133192"))
		return
	end

	MyPrint("self.m_itemId", self.m_itemId)
	local boxInfoView = Drequire("game.NewDailyActive2025.NewDailyActiveBoxInfoView2025"):create(self.m_itemId, self:getTag())
	PopupViewController:call("addPopupView", boxInfoView)
end

function NewDailyActiveBoxCell:onEnter()
	local function callback1(pObj) self:updateInfo(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_BOX_INIT_2025')
end

function NewDailyActiveBoxCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_BOX_INIT_2025')
end

function NewDailyActiveBoxCell:onCleanup()
	-- body
end

return NewDailyActiveView2025