local GuideKey = ""
local OFFSETX = 30
local DAILYQEUST_INIT = "DAILYQEUST_INIT"
local DAILYQEUST_BOX_INIT = "DAILYQEUST_BOX_INIT"

local integrateDailyActiveView = class("integrateDailyActiveView",
	function() 
		return PopupBaseView:create() 
	end
)
integrateDailyActiveView.__index = integrateDailyActiveView

local DailyActiveCell = class("DailyActiveCell",
	function() 
		return cc.Layer:create() 
	end
)
DailyActiveCell.__index = DailyActiveCell

DailyActiveBoxInfoCellOwner = DailyActiveBoxInfoCellOwner or {}
ccb["DailyActiveBoxInfoCellOwner"] = DailyActiveBoxInfoCellOwner

local DailyActiveBoxInfoCell = class("DailyActiveBoxInfoCell",
	function() 
		return cc.Node:create() 
	end
)
DailyActiveBoxInfoCell.__index = DailyActiveBoxInfoCell

local activeView

function integrateDailyActiveView:create(viewSize)
	dump("integrateDailyActiveView:initView33+++")
	activeView = integrateDailyActiveView.new()
	if (activeView:initView(viewSize)) then
	dump("integrateDailyActiveView:initView36+++")
		return activeView
	end
	dump("integrateDailyActiveView:initView38+++")
end

local function isIPadLike( )
	local ipadlike = CCCommonUtilsForLua:isIosAndroidPad()
	return ipadlike
end

function integrateDailyActiveView:initView(viewSize)
	-- dump("integrateDailyActiveView:initView+++")
	dump("integrateDailyActiveView:initView49+++")
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)
		CCLoadSprite:call("doResourceByCommonIndex", 101, true)
		CCLoadSprite:call("loadDynamicResourceByName", "goods")

		self.m_rewardWidth = 0

		local proxy = cc.CCBProxy:create()
		local ccbUri = "integrateDailyactiveView.ccbi"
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

	    local scale = 1
	    if isIPadLike() then 
	    	scale = 1.8
	    end
	    local listNodeSize = self.m_listNode:getContentSize()
	    local newNodeSize = CCSizeMake(listNodeSize.width, listNodeSize.height/scale)
	    self.m_listNode:setContentSize(newNodeSize)

	    self:onGameTick(0)
	    self.m_titleTTF1:setString(getLang("133103"))
	    self.m_numTTF0:setString(getLang("133105"))

	    local activePoints = DailyActiveController:call("getActivePoints")
	    self.m_numTTF1:setString(tostring(activePoints))
	    --todo getOriginScaleX
	    local scaleX = self.m_numTTF0:getScaleX()
	    if (CCCommonUtilsForLua:call("isFlip") == false) then
	    	local labelX = self.m_numTTF0:getPositionX()
	    	local labelWidth = self.m_numTTF0:getContentSize().width
	    	self.m_numTTF1:setPositionX(labelX + labelWidth* scaleX + 10)
	    end

	    -- self.m_data = CCArray:create()
	    -- self.m_data:retain()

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
	    self.m_headNode2 = cc.Node:create()

	    local sp = CCLoadSprite:call("createSprite", "daily_quest_shape.png") --向下的箭头
	    if (self.ipadlike) then
	    	sp:setPositionY(-20)
	    else
	    	sp:setPositionY(30)
	    end
	    self.m_headNode2:addChild(sp, 1)

	    local labelBm = CCLabelIFBMFont:call("create", "Arial_Bold_Border.fnt") --当前值
	    if (labelBm) then
	    	labelBm:call("setDimensions", CCSizeMake(0, 30))
	    	labelBm:call("setColor", cc.c3b(255, 255, 255))
	    	tolua.cast(labelBm, "cc.Node"):setAnchorPoint(ccp(0.5, 0.5))
	    	tolua.cast(labelBm, "cc.Node"):setTag(2)

	    	-- if (self.ipadlike) then tolua.cast(labelBm, "cc.Node"):setScale(0.2) end
	    	if isIPadLike() then
	    		labelBm:setPositionY(-45)
	    	end
	    	self.m_headNode2:addChild(tolua.cast(labelBm, "cc.Node") , 2)
	    end

	    if (DailyActiveController:call("getHasInit")) then
	    	self:reloadData()
	    else
	    	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)
	    	self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))
	    	self.m_waitInterface:setPosition(ccp(newNodeSize / 2, newNodeSize / 2))
	    	DailyActiveController:call("getDataFormServer")
	    end

	    local boxNum = DailyActiveController:call("getHaveGetBoxNum")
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
		self:setPositionY( viewSize.height - selfSize.height)

		self = tolua.cast(self, "PopupBaseView")
		self:call("removeModelLayer")
	    return true
	end

	return false
end

function integrateDailyActiveView:getGuideNode(key)
	if (key == "DailyActive_guide1" and self.m_guide1Node) then
		GuideKey = key
		return self.m_guide1Node
	elseif (key == "DailyActive_guide2" and self.m_listNode) then
		GuideKey = key
		return self.m_listNode
	end
end

function integrateDailyActiveView:reloadData(pObj)
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	self.m_isBack = false
	self.m_pointArray = {}

	if self.m_data then self.m_data:release() end
	self.m_data = DailyActiveController:call("getSortItemArr")
	self.m_data:retain()

	self:reInitBoxInfo()
	self.m_tableView:setTouchEnabled(true)
	self.m_tableView:reloadData()

	if (#self.m_pointArray <= 0) then self:scheduleUpdate() end
end

function integrateDailyActiveView:reInitBoxInfo(pObj)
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

	local totalScore = DailyActiveController:call("getTotalPoint")
	local nowScore = DailyActiveController:call("getPreActPoint")
	nowScore = (nowScore > totalScore) and totalScore or nowScore
	self.m_hasGoWidth = self:getGoWidth(nowScore)
	self.m_progress:setPreferredSize(CCSizeMake(OFFSETX + self.m_hasGoWidth, self.m_progress:getContentSize().height))

	local label = tolua.cast(self.m_headNode2:getChildByTag(2), "cc.LabelBMFont")
	label:setString(tostring(nowScore))

	nowScore = DailyActiveController:call("getActivePoints")
	DailyActiveController:call("setPreActPoint", nowScore)
	nowScore = (nowScore > totalScore) and totalScore or nowScore

	self.m_needGoWidth =  self:getGoWidth(nowScore)
	self.m_numTTF1:setString(tostring(DailyActiveController:call("getActivePoints")))

	local maxdx = self.m_scrollView:maxContainerOffset().x
	if (self.m_hasGoWidth > 560) then
		self.m_scrollView:setContentOffset(ccp(560 - self.m_hasGoWidth - 115, 0))
	end

	if (self.m_rewardWidth > 0) then
		local offsetX = -1 * self.m_rewardWidth + self.defaultWidth + 50
		offsetX = (offsetX < 0) and offsetX or 0
		self.m_scrollView:setContentOffset(ccp(offsetX, 0))

		local pNodeReward
		local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")

		local i = 0
		--dump(boxInfo)
		for index, value in ipairs4ScatteredT(boxInfo) do
			--MyPrint(index, value)
			local state = value:getProperty("state")
			if (state == BOX_COMPLETE) then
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
	self.m_headNode2:setPositionX(x)

	self:unscheduleUpdate()
	self.m_scrollView:setTouchEnabled(false)
end

function integrateDailyActiveView:getGoWidth(nowScore)
	local goWidth = 0.0
	local boxMap = DailyActiveController:call("shared"):call("m_boxInfo")

	local i = 0
	local perKey = 0
	local maxPosX = 0
	local minPosX = 0
	local maxPoint = 0

	--dump(boxMap)
	for index, value in ipairs4ScatteredT(boxMap) do
		--MyPrint(index, value)
		if (nowScore <= value:getProperty("point")) then
			maxPoint = value:getProperty("point")
			maxPosX = self.m_posMap[index]
			break
		end

		perKey = index
	end

	minPosX = (perKey == 0) and 0 or self.m_posMap[perKey]
	local minPoint = (perKey == 0) and 0 or boxMap[perKey]:getProperty("point")
	local offSexX = (nowScore == 0) and 0 or 44
	goWidth = ((nowScore - minPoint) / (maxPoint - minPoint)) * (maxPosX - minPosX) + minPosX + offSexX
	return goWidth
end

function integrateDailyActiveView:addScrollChild()
	self.m_posMap = {}
	self.m_progress:retain()
	self.m_headNode:retain()
	self.m_headNode2:retain()
	self.m_progress:removeFromParent()
	self.m_headNode:removeFromParent()
	self.m_headNode2:removeFromParent()
	if false and self.ipadlike then self.m_progress:setPosition(ccp(-OFFSETX, 88))
	else self.m_progress:setPosition(ccp(-OFFSETX, 48)) end

	if (self.ipadlike) then
		self.m_headNode2:setPosition(ccp(0, 100))
		self.m_headNode:setPosition(ccp(0, 100))
	else
		self.m_headNode2:setPosition(ccp(0, 55))
		self.m_headNode:setPosition(ccp(0, 55))
	end
	self.m_scrollView:addChild(self.m_progress)
	self.m_scrollView:addChild(self.m_headNode)

	local cell0 = DailyActiveBoxInfoCell:create("")
	cell0:setPositionX(-23)
	if false and self.ipadlike then cell0:setPositionX(-48) end
	self.m_scrollView:addChild(cell0)

	self.defaultWidth = 112
	if false and self.ipadlike then self.defaultWidth = 224 end

	local boxMap = DailyActiveController:call("shared"):call("m_boxInfo")

	local i = 0
	local posX = 0
	local rewardPro = 0
	local progressWidth = 0
	local isHaveReward = false

	--dump(boxMap)
	for index, value in ipairs4ScatteredT(boxMap) do
		--MyPrint(index, value)
		local sprType = 0
		local mainCityLv = FunBuildController:call("getMainCityLv")
		if (mainCityLv >= 20) then
			if (i == 3) then
				sprType = 1
			elseif (i == 7) then
				sprType = 2
			end
		end
		MyPrint("DailyActiveBoxInfoCell create", index, sprType)
		local cell = DailyActiveBoxInfoCell:create(tostring(index), sprType)
		cell:setTag(i + 1)
		self.m_scrollView:addChild(cell)

		posX = self.defaultWidth * i + 70
		if (false and self.ipadlike) then
			posX = self.defaultWidth * i + 140
		end

		cell:setPositionX(posX)
		self.m_posMap[index] = posX
		progressWidth = progressWidth + self.defaultWidth
		i = i + 1

		local state = value:getProperty("state")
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

	self.m_scrollView:addChild(self.m_headNode2)
	self.m_progress:release()
	self.m_headNode:release()
	self.m_headNode2:release()


	if (self.ipadlike) then
		progressWidth = progressWidth + 230
	else
		progressWidth = progressWidth + 115
	end

	local size = self.m_scrollView:getContentSize()
	self.m_scrollView:setContentSize(CCSizeMake(progressWidth, size.height))
end

function integrateDailyActiveView:update(dt)
	self.m_hasGoWidth = self.m_hasGoWidth + dt * 60
	local labelIf = self.m_headNode2:getChildByTag(2)
	local score = tonumber(labelIf:call("getString"))
	score = score + 1
	local activePoints = DailyActiveController:call("getActivePoints")
	score = score > activePoints and activePoints or score
	labelIf:call("setString", tostring(score))

	if (self.m_hasGoWidth >= self.m_needGoWidth) then
		labelIf:call("setString", tostring(activePoints))
		self.m_hasGoWidth = self.m_needGoWidth
		self:unscheduleUpdate()
		self.m_scrollView:setTouchEnabled(true)
	end

	if (self.m_needGoWidth > 560 and self.m_hasGoWidth > 280) then
		if (self.m_rewardWidth <= 0) then
			self.m_scrollView:setContentOffset(ccp(self.m_scrollView:getContentOffset().x - dt * 60, 0))
		end
	end

	local x = self.m_progress:getPreferredSize().width - OFFSETX
	self.m_headNode:setPositionX(x)
	self.m_headNode2:setPositionX(x)
	self.m_progress:setPreferredSize(CCSizeMake(self.m_hasGoWidth + OFFSETX, self.m_progress:getContentSize().height))
end

function integrateDailyActiveView:onGameTick(dt)
	local timeStamp = GlobalData:call("getTimeStamp")
	local tomorrowTime = DailyActiveController:call("getTomorrowTime")
	if (tomorrowTime <= timeStamp) then
		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)

		self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))

		local listSize = self.m_listNode:getContentSize()
		self.m_waitInterface:setPosition(ccp(listSize.width / 2, listSize.height / 2))

		DailyActiveController:call("resetAllData")
	else
		local tomorrow_time = GlobalData:call("shared"):getProperty("tomorrow_time")
		local lastTime = tomorrow_time - timeStamp
		self.m_titleTTF0:setString(getLang("133106", CC_SECTOA(lastTime)))
	end
end

function integrateDailyActiveView:cellCallBack()
	if (self.m_isBack) then return end
	self.m_isBack = true

	local count = #self.m_pointArray
	for i = 1, count do
		local point = self.m_pointArray[i]
		self:playParticle(point)
	end
	self:scheduleUpdate()
end

function integrateDailyActiveView:playParticle(p)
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

function integrateDailyActiveView:particleBack(pObj)
	if pObj then pObj:removeFromParent() end
	local count = self.m_particleNode:getChildrenCount()
	if (count == 0) then
		local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")

		for k, v in pairs(itemInfo) do
			v:setProperty("isNew", false)
		end

		if self.m_data then self.m_data:release() end
		self.m_data = DailyActiveController:call("getSortItemArr")
		self.m_data:retain()
		self.m_tableView:reloadData()
	end
end

function integrateDailyActiveView:onTouchBegan(x, y)
	return true
end

function integrateDailyActiveView:onTouchEnded(x, y)
	if (GuideKey == "DailyActive_guide1" and self.m_guide1Node and isTouchInside(self.m_guide1Node, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide1"))
	elseif (GuideKey == "DailyActive_guide2" and self.m_listNode and isTouchInside(self.m_listNode, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide2"))
	end
end

function integrateDailyActiveView:scrollViewDidScroll(view)
	--MyPrint("integrateDailyActiveView:scrollViewDidScroll")
	--if (view ~= self.m_scrollView) then return end
	local maxdx = self.m_scrollView:maxContainerOffset().x
	local dx = self.m_scrollView:getContentOffset().x
	if (dx > maxdx) then self.m_scrollView:setContentOffset(ccp(maxdx, 0)) end
end

function integrateDailyActiveView:gridAtIndex(tab, idx)
	if (idx >= self.m_data:count()) then return end
	local cell = tab:dequeueGrid()
	local itemId = self.m_data:objectAtIndex(idx):getCString()
	local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
	itemInfo = itemInfo[itemId]

	if (itemInfo:getProperty("isNew")) then
		dump("+++590")
		local x = 208 * (idx % 3)
		local y = 309 * (idx / 3)
		local p = ccp(x - 238, -70 - y)
		p = self.m_subNode:convertToWorldSpace(p)
		self.m_pointArray[#self.m_pointArray + 1] = p
	end

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(itemId) end
	else
	 	local node = DailyActiveCell:create(itemId)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		if isIPadLike() then
			node:setScale(1/2.4)
			node:setPositionX(-120)
			node:setPositionY(-160)
		end
		node.newParentNode = self.m_listNode
		cell:addChild(node)
	end

	if (itemInfo:getProperty("isNew")) then
		itemInfo:setProperty("isNew", false)
	end

	return cell
end

function integrateDailyActiveView:numberOfCellsInTableView(tab)
	local cellNum = self.m_data:count()
	return math.floor(cellNum /3 + (cellNum % 3 == 0 and 0 or 1))
end

function integrateDailyActiveView:numberOfGridsInCell(tab)
	return 3
end

function integrateDailyActiveView:gridSizeForTable(tab)
	if (self.ipadlike) then
		-- return 484, 580
		return 180, 245
	else
		return 190, 285
	end
end

function integrateDailyActiveView:onEnter()
	self.tickSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onGameTick() end, 1, false)
	local function callback1(pObj) self:reloadData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_INIT)
	self:setTitleName(getLang("133104"))

	local function callback2(pObj) 
		-- dump(MSG_UPDATE_WELFARE_ICON_TIP_DATA_READY,"integrateDaily DAILYQEUST_BOX_INIT is bakkkkk+++")
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDailyActive"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, DAILYQEUST_BOX_INIT)        
end

function integrateDailyActiveView:onExit()
	if self.tickSchedule then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.tickSchedule) end
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
	self:unscheduleUpdate()
end

function integrateDailyActiveView:onCleanup()
	-- if self.m_data then self.m_data:release() end
	self:unscheduleUpdate()
	activeView = nil
end

function integrateDailyActiveView:scheduleUpdate()
	if self.entry then self:unscheduleUpdate() end
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function integrateDailyActiveView:unscheduleUpdate()
	if self.entry then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry) end
	self.entry = nil
end

function integrateDailyActiveView:onShowHand(posX)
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

function integrateDailyActiveView:hideFlyArrow(dt)
	self.m_flyArrow:setVisible(false)
	self.m_flyArrow:stopAllActions()
end


--CLASS DailyActiveCell 任务cell
function DailyActiveCell:create(itemId)
	local node = DailyActiveCell.new()
	if node:initNode(itemId) then
		return node
	end
end

function DailyActiveCell:initNode(itemId)
	local ccbUri = "DailyactiveViewCell_lua.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	-- dump(node:getContentSize(), "+++694")
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(itemId)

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

function DailyActiveCell:setData(itemId)
	self.m_itemId = itemId

	local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
	itemInfo = itemInfo[itemId]

	self.m_titleTTF:setString(itemInfo:getProperty("name"))
	fitMarqueeStyle(self.m_titleTTF)

	--跑马灯不用防爆框。
	-- local fh = self.m_titleTTF:getContentSize().height
	-- if (CCCommonUtilsForLua:isIosAndroidPad()) then
	-- 	if (fh > 110) then self.m_titleTTF:setScaleY(110 / fh) end
	-- else
	-- 	if (fh > 60) then self.m_titleTTF:setScaleY(60 /fh) end
	-- end

	local levelStr = "+" .. tostring(itemInfo:getProperty("point"))
	self.m_levelTTF:setString(levelStr)

	local times = itemInfo:getProperty("times")
	local totalTimes = itemInfo:getProperty("totalTimes")
	local per = times / totalTimes
	per = per > 1 and 1 or per

	local num = string.format("%.0f", per * 100) .. "%"
	self.m_numTTF:setString(num)
	self.m_comTTF:setString(getLang("133109"))

	local frame = CCLoadSprite:call("loadResource", itemInfo:getProperty("icon"))
	self.m_icon:setSpriteFrame(frame)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 230, true)
	else
		CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 144, true)
	end

	self.m_completeNode:setVisible(false)
	self.m_lockNode:setVisible(false)
	self.m_spineNode:setVisible(false)
	self.m_spineNode:removeAllChildren()

	-- CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_ttfBg, false)

	local unlock = itemInfo:getProperty("unlock")
	local playAni = itemInfo:getProperty("playAni")
	local hasComplete = itemInfo:getProperty("hasComplete")

	if (unlock or playAni) then
		self.m_lockNode:setVisible(true)

		-- CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, true)
		CCCommonUtilsForLua:setSpriteGray(self.m_icon, true)
		CCCommonUtilsForLua:setSpriteGray(self.m_ttfBg, true)

		if (playAni) then
			self.m_lockNode:setVisible(false)
			self.m_spineNode:setVisible(true)
			itemInfo:setProperty("playAni", false)

			--todo IFDailyActiveNode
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
	elseif	(hasComplete) then
		self.m_completeNode:setVisible(true)
		if (itemInfo:getProperty("isNew")) then self:doAniAction() end
	end
end

function DailyActiveCell:doAniAction()
	local originY = 0.0
	local childTable = self.m_completeNode:getChildren()
	local child = childTable[4]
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

function DailyActiveCell:aniComplete()
	-- local view = PopupViewController:call("getCurrentPopupView")
	-- if (activeView and (activeView == view)) then
		activeView:cellCallBack()
	-- end
end

function DailyActiveCell:spineCallBack()
	-- CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_ttfBg, false)

	self.m_lockNode:setVisible(false)
	self.m_spineNode:setVisible(false)
end

function DailyActiveCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
	-- local view = PopupViewController:call("getCurrentPopupView")
	-- if (activeView and (activeView == view)) then
	-- 	return activeView.m_listNode
	-- end
end

function DailyActiveCell:onTouchBegan(x, y)
	-- dump({x,y},"DailyActiveCell:onTouchBegan+++")
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end

	-- dump({x,y},"DailyActiveCell:onTouchBegan1+++")
	if (isTouchInside(node, x, y) and isTouchInside(self.m_bgIcon, x, y)) then
		if (GuideKey == "DailyActive_guide2") then return false end

		dump({x,y},"DailyActiveCell:onTouchBegan2+++")
		self.m_touchPoint = ccp(x, y)
		self.m_ownNode:setScale(0.9)
		return true
	end
	-- dump({x,y},"DailyActiveCell:onTouchBegan3+++")
	return false
end

function DailyActiveCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end

	self.m_ownNode:setScale(1.0)
	
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_bgIcon, x, y)) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
		local info = itemInfo[self.m_itemId]
		if (info:getProperty("unlock")) then
			local tip = TipsView:call("create", getLang("133108", tostring(info:getProperty("unlockLevel"))))
			PopupViewController:call("addPopupView", tip)
		else
			local itemInfoView = require("game.Tavern.DailyActiveItemInfoView"):create(self.m_itemId)
			PopupViewController:call("addPopupView", itemInfoView)
		end
	end
end

--class DailyActiveBoxInfoCell
function DailyActiveBoxInfoCell:create(itemId, sprType)
	local node = DailyActiveBoxInfoCell.new()
	if (node:initNode(itemId, sprType)) then
		return node
	end
end

function DailyActiveBoxInfoCell:initNode(itemId, sprType)
	local ccbUri = "DailyActiveBoxInfoCell_lua.ccbi"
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
	if isIPadLike() then
		node:setScale(0.5)
	end
	self:setContentSize(node:getContentSize())
	self:setAnchorPoint(ccp(0.5, 0.5))

	self.m_btnTTF:setVisible(false)
	self.m_btnTTF:setString(getLang("133107"))

	self.m_itemId = itemId
	self.m_sprType = sprType or 0
	self.animationManager = ccb["DailyActiveBoxInfoCellOwner"]["mAnimationManager"]
	--self.m_rewardSp:setScale(0.6)
	MyPrint("self.m_sprType", self.m_itemId, self.m_sprType)

	if (string.len(self.m_itemId) == 0) then
		self.m_particleNode:setVisible(false)
		self.m_rewardSp:setVisible(false)
		self.m_pointTTF:setString("0")
		self.m_spr:setVisible(false)
	else
		local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
		--dump(boxInfo, "DailyActiveController m_boxInfo")
		local info = boxInfo[tonumber(self.m_itemId)]
		self.m_particleNode:setVisible(true)
		self.m_pointTTF:setString(tostring(info:getProperty("point")))
		self.m_spr:setVisible(true)
		--self.m_rewardNode:setScale(0.6)
		if (self.m_sprType == 1) then
			local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("item658.png")
			if (ret) then
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item658.png"))
			else
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
			end
			self.m_rewardNode:setScale(1.2)
		elseif (self.m_sprType == 2) then
			local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("item610.png")
			if (ret) then
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item610.png"))
			else
				self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
			end
			self.m_rewardNode:setScale(1.2)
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

function DailyActiveBoxInfoCell:updateInfo(pObj)
	self.m_particleNode:removeAllChildren()
	self.m_particleNode2:removeAllChildren()
	self.m_btnTTF:setVisible(false)

	if (string.len(self.m_itemId) == 0) then return end

	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	self.m_rewardSp:stopAllActions()

	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		local prefix = "Feedback_"
		local count = 4
		for i = 2, count do
			local particle = ParticleController:call("createParticle", prefix .. i)
			particle:setPositionType(1)
			self.m_particleNode:addChild(particle)
		end

		local particle2 = ParticleController:call("createParticle", "Feedback_1")
		particle2:setPositionType(1)
		self.m_particleNode2:addChild(particle2)
		self.animationManager:runAnimationsForSequenceNamed("Action")
	else
		self.animationManager:runAnimationsForSequenceNamed("Default")
	end

	if (state == BOX_GET_REWARD) then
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

function DailyActiveBoxInfoCell:onTouchBegan(x, y)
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

function DailyActiveBoxInfoCell:onTouchEnded(x, y)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	local state = info:getProperty("state")

	-- 判断是否是最后一档宝箱（积分最高），如果是则发送打点
	local currentPoint = info:getProperty("point")
	local isLastTier = true
	for _, v in ipairs4ScatteredT(boxInfo) do
		if v:getProperty("point") > currentPoint then
			isLastTier = false
			break
		end
	end
	if isLastTier then
		LogController:sendUserBehaviorEvent("dailytasks", 0, "", "", "", "dailytasks_" .. tostring(currentPoint))
	end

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
	-- if (state == BOX_GET_REWARD) then
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("133192"))
	-- 	return
	-- end

	MyPrint("self.m_itemId", self.m_itemId)
	local boxInfoView = require("game.Tavern.DailyActiveBoxInfoView"):create(self.m_itemId, self:getTag())
	PopupViewController:call("addPopupView", boxInfoView)
end

function DailyActiveBoxInfoCell:onEnter()
	local function callback1(pObj) self:updateInfo(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_BOX_INIT)
end

function DailyActiveBoxInfoCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
end

function DailyActiveBoxInfoCell:onCleanup()
	-- body
end

return integrateDailyActiveView