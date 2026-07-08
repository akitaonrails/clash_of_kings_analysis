local GuideKey = ""
local OFFSETX = 30
local DAILYQEUST_INIT = "DAILYQEUST_INIT"
local DAILYQEUST_BOX_INIT = "DAILYQEUST_BOX_INIT"
local DAILYQEUST_WEEKLY_BOX_INIT = "DAILYQEUST_WEEKLY_BOX_INIT"
local MSG_STATUS_PUSH = "MSG_STATUS_PUSH"

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local NewDailyActiveView = class("NewDailyActiveView",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveView.__index = NewDailyActiveView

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

function NewDailyActiveView:create(viewSize)
	activeView = NewDailyActiveView.new()
	if (activeView:initView(viewSize)) then
		return activeView
	end
end

local function isIPadLike( )
	local ipadlike = CCCommonUtilsForLua:isIosAndroidPad()
	return ipadlike
end

function NewDailyActiveView:initView(viewSize)
	-- dump("NewDailyActiveView:initView+++")
	if (self:init(true, 0)) then
		self:call("setViewSwallowTouch", false)
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)
		CCLoadSprite:call("doResourceByCommonIndex", 101, true)
		CCLoadSprite:call("loadDynamicResourceByName", "goods")

		self.m_rewardWidth = 0

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveView.ccbi"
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
		if CCCommonUtilsForLua:isFunOpenByKey("privilege_card_go") then
			self.m_statusCard:setVisible(true)
			-- 设置滑动列表大小
			self.m_listNode:setContentSize(cc.size(nodeSize.width, viewSize.height - 450))
		else
			self.m_statusCard:setVisible(false)
			self.m_completeButton:setPositionY(self.m_completeButton:getPositionY() + 50)
			self.m_line:setPositionY(self.m_line:getPositionY() + 50)
			self.m_listNode:setPositionY(self.m_listNode:getPositionY() + 50)
			-- 设置滑动列表大小
			self.m_listNode:setContentSize(cc.size(nodeSize.width, viewSize.height - 450 + 50))
		end

	    local scale = 1
	    -- if isIPadLike() then 
	    -- 	scale = 1.8
	    -- end
	    local listNodeSize = self.m_listNode:getContentSize()
	    local newNodeSize = CCSizeMake(listNodeSize.width, listNodeSize.height/scale)
	    self.m_listNode:setContentSize(newNodeSize)

	    self:onGameTick(0)
	    -- self.m_titleTTF1:setString(getLang("133103")) -- 待处理

	    self.m_numTTF0:setString(getLang("4249102"))
	    local activePoints = DailyActiveController:call("getActivePoints")
	    self.m_numTTF1:setString(tostring(activePoints))
	    if (CCCommonUtilsForLua:call("isFlip") == false) then
	    	local labelX     = self.m_numTTF0:getPositionX()
	    	local labelWidth = self.m_numTTF0:getContentSize().width
	    	local scaleX     = self.m_numTTF0:getScaleX()
	    	self.m_numTTF1:setPositionX(labelX + labelWidth * scaleX + 10)
	    end

	    self.m_pointLabel:setString(getLang("4249101"))
	    local weeklyActivePoints = DailyActiveController:call("getWeeklyActivePoints")
	    self.m_pointNumLabel:setString(tostring(weeklyActivePoints))
	    if (CCCommonUtilsForLua:call("isFlip") == false) then
	    	local labelX     = self.m_pointLabel:getPositionX()
	    	local labelWidth = self.m_pointLabel:getContentSize().width
	    	local scaleX     = self.m_pointLabel:getScaleX()
	    	self.m_pointNumLabel:setPositionX(labelX + labelWidth * scaleX + 10)
	    end

		-- NewDailyActive
		self:initWeeklyBoxInfo()
		CCCommonUtilsForLua:setButtonTitle(self.m_completeButton, getLang("4249104"))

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
	    self.m_headNode2:setVisible(false)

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
	    	self:updateWeeklyBoxInfo()
	    	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_listNode)
	    	self.m_waitInterface:setAnchorPoint(ccp(0.5, 0.5))
	    	self.m_waitInterface:setPosition(ccp(newNodeSize.width / 2, newNodeSize.height / 2))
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
		-- self:setPositionY( viewSize.height - selfSize.height)
		self:setPositionY(viewSize.height)

		self = tolua.cast(self, "PopupBaseView")
		self:call("removeModelLayer")
	    return true
	end

	return false
end

function NewDailyActiveView:getGuideNode(key)
	if (key == "DailyActive_guide1" and self.m_guide1Node) then
		GuideKey = key
		return self.m_guide1Node
	elseif (key == "DailyActive_guide2" and self.m_listNode) then
		GuideKey = key
		return self.m_listNode
	end
end

function NewDailyActiveView:reloadData(pObj)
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
	self:updateWeeklyBoxInfo()
	self.m_tableView:setTouchEnabled(true)
	self.m_tableView:reloadData()

	if (#self.m_pointArray <= 0) then self:scheduleUpdate() end
end

function NewDailyActiveView:reInitBoxInfo(pObj)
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

	self.m_pointNumLabel:setString(DailyActiveController:call("getWeeklyActivePoints"))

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

function NewDailyActiveView:getGoWidth(nowScore)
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
	local offSexX = (nowScore == 0) and 0 or OFFSETX
	goWidth = ((nowScore - minPoint) / (maxPoint - minPoint)) * (maxPosX - minPosX) + minPosX + offSexX
	return goWidth
end

function NewDailyActiveView:addScrollChild()
	for i = 1, #self.m_boxTab do
		if self.m_boxTab[i] then
			self.m_boxTab[i]:removeFromParent()
		end
	end
	self.m_boxTab = {}
	self.m_posMap = {}
	self.m_progress:retain()
	self.m_headNode:retain()
	self.m_headNode2:retain()
	self.m_progress:removeFromParent()
	self.m_headNode:removeFromParent()
	self.m_headNode2:removeFromParent()
	if false and self.ipadlike then self.m_progress:setPosition(ccp(-OFFSETX, 60))
	else self.m_progress:setPosition(ccp(-OFFSETX, 30)) end

	if (self.ipadlike) then
		self.m_headNode2:setPosition(ccp(0, 100))
		self.m_headNode:setPosition(ccp(0, 38))
	else
		self.m_headNode2:setPosition(ccp(0, 55))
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

	local boxMap = DailyActiveController:call("shared"):call("m_boxInfo")

	local i = 0
	local posX = 0
	local rewardPro = 0
	local progressWidth = 0
	local isHaveReward = false

	--dump(boxMap)
	local count = 0
	for index, value in ipairs4ScatteredT(boxMap) do
		count = count + 1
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
		MyPrint("NewDailyActiveBoxCell create", index, sprType)
		local cell = NewDailyActiveBoxCell:create(tostring(index), sprType, count)
		cell:setTag(i + 1)
		self.m_scrollView:addChild(cell)
		self.m_boxTab[#self.m_boxTab + 1] = cell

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

function NewDailyActiveView:update(dt)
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

function NewDailyActiveView:onGameTick(dt)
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
		self.m_titleTTF0:setString(getLang("4249103", CC_SECTOA(lastTime)))
	end
	local nextWeekTime = DailyActiveController:call("getNextWeekTime")
	if nextWeekTime > timeStamp then
		local lastTime = nextWeekTime / 1000 - timeStamp
		self.m_timeLabel:setString(getLang("4249103", CC_SECTOA(lastTime)))
	end
end

function NewDailyActiveView:cellCallBack()
	if (self.m_isBack) then return end
	self.m_isBack = true

	local count = #self.m_pointArray
	for i = 1, count do
		local point = self.m_pointArray[i]
		self:playParticle(point)
	end
	self:scheduleUpdate()
end

function NewDailyActiveView:playParticle(p)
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

function NewDailyActiveView:particleBack(pObj)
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

function NewDailyActiveView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveView:onTouchEnded(x, y)
	if (GuideKey == "DailyActive_guide1" and self.m_guide1Node and isTouchInside(self.m_guide1Node, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide1"))
	elseif (GuideKey == "DailyActive_guide2" and self.m_listNode and isTouchInside(self.m_listNode, x, y)) then
		GuideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("DailyActive_guide2"))
	elseif isTouchInside(self.m_boxCloseSprite[1], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[1], x, y) then
		if self.m_weeklyBoxId[1] ~= "" then
			local boxInfoView = Drequire("game.NewDailyActive.NewDailyActiveWeeklyBoxInfoView"):create(self.m_weeklyBoxId[1], 1)
			PopupViewController:call("addPopupView", boxInfoView)
		end

	elseif isTouchInside(self.m_boxCloseSprite[2], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[2], x, y) then
		if self.m_weeklyBoxId[2] ~= "" then
			local boxInfoView = Drequire("game.NewDailyActive.NewDailyActiveWeeklyBoxInfoView"):create(self.m_weeklyBoxId[2], 2)
			PopupViewController:call("addPopupView", boxInfoView)
		end

	elseif isTouchInside(self.m_boxCloseSprite[3], self.m_touchPoint.x, self.m_touchPoint.y) and isTouchInside(self.m_boxCloseSprite[3], x, y) then
		if self.m_weeklyBoxId[3] ~= "" then
			local boxInfoView = Drequire("game.NewDailyActive.NewDailyActiveWeeklyBoxInfoView"):create(self.m_weeklyBoxId[3], 3)
			PopupViewController:call("addPopupView", boxInfoView)
		end

	end
end

function NewDailyActiveView:scrollViewDidScroll(view)
	--MyPrint("NewDailyActiveView:scrollViewDidScroll")
	--if (view ~= self.m_scrollView) then return end
	local maxdx = self.m_scrollView:maxContainerOffset().x
	local dx = self.m_scrollView:getContentOffset().x
	if (dx > maxdx) then self.m_scrollView:setContentOffset(ccp(maxdx, 0)) end
end

function NewDailyActiveView:gridAtIndex(tab, idx)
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
	 	local node = NewDailyActiveCell:create(itemId)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		if isIPadLike() then
			node:setScale(1 / 2.4)
			node:setPositionX(-105)
			node:setPositionY(-130)
		end
		node.newParentNode = self.m_listNode
		cell:addChild(node)
	end

	if (itemInfo:getProperty("isNew")) then
		itemInfo:setProperty("isNew", false)
	end

	return cell
end

function NewDailyActiveView:numberOfCellsInTableView(tab)
	local cellNum = self.m_data:count()
	return math.floor(cellNum /3 + (cellNum % 3 == 0 and 0 or 1))
end

function NewDailyActiveView:numberOfGridsInCell(tab)
	return 3
end

function NewDailyActiveView:gridSizeForTable(tab)
	if self.ipadlike then
		return 210, 250
	else
		return 210, 260
	end

end

function NewDailyActiveView:onEnter()
	if self.tickSchedule then
		unscheduleLuaScriptFunc(self.tickSchedule)
		self.tickSchedule = nil
	end
	self.tickSchedule = scheduleLuaScriptFunc(self, self.onGameTick)
	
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

	local function callback3(pObj)
		self:updateWeeklyBoxInfo(pObj)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDailyActive"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
	end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, DAILYQEUST_WEEKLY_BOX_INIT)

	self:UpdateStatusCard()
	CCSafeNotificationCenter:registerScriptObserver(self, self:registerHandler(self.UpdateStatusCard), MSG_STATUS_PUSH)

end

function NewDailyActiveView:UpdateStatusCard()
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
end

function NewDailyActiveView:onExit()
	if self.tickSchedule then
		unscheduleLuaScriptFunc(self.tickSchedule)
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_WEEKLY_BOX_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_STATUS_PUSH)
	self:unscheduleUpdate()
end

function NewDailyActiveView:onCleanup()
	-- if self.m_data then self.m_data:release() end
	self:unscheduleUpdate()
	activeView = nil
	dump("NewDailyActiveView:onCleanup----")
end

function NewDailyActiveView:scheduleUpdate()
	if self.entry then self:unscheduleUpdate() end
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function NewDailyActiveView:unscheduleUpdate()
	if self.entry then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry) end
	self.entry = nil
end

function NewDailyActiveView:onShowHand(posX)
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

function NewDailyActiveView:hideFlyArrow(dt)
	self.m_flyArrow:setVisible(false)
	self.m_flyArrow:stopAllActions()
end

-- NewDailyActive

function NewDailyActiveView:onCompleteButtonClick()
	local view = Drequire("game.NewDailyActive.NewDailyActiveQuicklyView"):create()
	PopupViewController:call("addPopupView", view)
end

function NewDailyActiveView:initWeeklyBoxInfo()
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

function NewDailyActiveView:updateWeeklyBoxInfo(pObj)
	for i = 1, 3 do
		self.m_weeklyBoxId[i] = ""
	end

	local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
	local j = 0
	for index, value in ipairs4ScatteredT(weeklyBoxInfo) do
		j = j + 1
		self.m_weeklyBoxId[j] = index
		self.m_weeklyBoxState[j] = value:getProperty("state")
	end

	self:updateWeeklyBoxUI()

end

function NewDailyActiveView:updateWeeklyBoxUI()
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
				CCCommonUtilsForLua:setSpriteGray(self.m_boxCloseSprite[i], true)
				self.m_boxOpenSprite[i]:setVisible(false)
				self.m_parNode[i]:setVisible(false)
				self.m_par2Node[i]:setVisible(false)

			end
		end
	end
end

function NewDailyActiveView:onStatusCardBuy()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
end

--CLASS NewDailyActiveCell 任务cell
function NewDailyActiveCell:create(itemId)
	local node = NewDailyActiveCell.new()
	if node:initNode(itemId) then
		return node
	end
end

function NewDailyActiveCell:initNode(itemId)
	local ccbUri = "NewDailyActiveCell.ccbi"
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

function NewDailyActiveCell:setData(itemId)
	self.m_itemId = itemId

	local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
	itemInfo = itemInfo[itemId]

	self.m_titleTTF:setString(itemInfo:getProperty("name"))
	self.m_titleTTF:setSystemFontSize(20)
	-- fitMarqueeStyle(self.m_titleTTF)

	--跑马灯不用防爆框。
	local fh = self.m_titleTTF:getContentSize().height
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		if (fh > 110) then 
			-- self.m_titleTTF:setScale(110 / fh) 
			self.m_titleTTF:setSystemFontSize(16)
		elseif (fh > 165) then
			self.m_titleTTF:setSystemFontSize(12)
		end
	else
		if (fh > 60) then 
			self.m_titleTTF:setSystemFontSize(16)
			-- self.m_titleTTF:setScale(60 / fh) 
		elseif(fh > 90) then
			self.m_titleTTF:setSystemFontSize(12)
		end
		
	end

	local levelStr = "+" .. tostring(itemInfo:getProperty("point"))
	self.m_levelTTF:setString(levelStr)

	local times = itemInfo:getProperty("times")
	local totalTimes = itemInfo:getProperty("totalTimes")
	local per = times / totalTimes
	per = per > 1 and 1 or per

	local num = string.format("%.0f", per * 100) .. "%"

	local point = itemInfo:getProperty("point")

	self.m_numTTF:setString(tostring(times * point) .. '/' .. tostring(totalTimes * point))
	self.m_proLabel:setString(num)
	self.m_proSprite:setScaleX(per)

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

	CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_ttfBg, false)

	local unlock = itemInfo:getProperty("unlock")
	local playAni = itemInfo:getProperty("playAni")
	local hasComplete = itemInfo:getProperty("hasComplete")

	if (unlock or playAni) then
		self.m_lockNode:setVisible(true)

		CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, true)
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

function NewDailyActiveCell:doAniAction()
	local originY = 0.0
	local childTable = self.m_completeNode:getChildren()
	local child = childTable[2]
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
	-- local view = PopupViewController:call("getCurrentPopupView")
	if activeView then
		activeView:cellCallBack()
	end
end

function NewDailyActiveCell:spineCallBack()
	CCCommonUtilsForLua:setSpriteGray(self.m_bgIcon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_icon, false)
	CCCommonUtilsForLua:setSpriteGray(self.m_ttfBg, false)

	self.m_lockNode:setVisible(false)
	self.m_spineNode:setVisible(false)
end

function NewDailyActiveCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
	-- local view = PopupViewController:call("getCurrentPopupView")
	-- if (activeView and (activeView == view)) then
	-- 	return activeView.m_listNode
	-- end
end

function NewDailyActiveCell:onTouchBegan(x, y)
	-- dump({x,y},"NewDailyActiveCell:onTouchBegan+++")
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end

	-- dump({x,y},"NewDailyActiveCell:onTouchBegan1+++")
	if (isTouchInside(node, x, y) and isTouchInside(self.m_bgIcon, x, y)) then
		if (GuideKey == "DailyActive_guide2") then return false end

		-- dump({x,y},"NewDailyActiveCell:onTouchBegan2+++")
		self.m_touchPoint = ccp(x, y)
		self.m_ownNode:setScale(0.9)
		return true
	end
	-- dump({x,y},"NewDailyActiveCell:onTouchBegan3+++")
	return false
end

function NewDailyActiveCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end

	self.m_ownNode:setScale(1.0)
	
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_bgIcon, x, y)) then
		local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
		local info = itemInfo[self.m_itemId]
		if (info:getProperty("unlock")) then
			local tip = TipsView:call("create", getLang("133108", tostring(info:getProperty("unlockLevel"))))
			PopupViewController:call("addPopupView", tip)
		else
			local itemInfoView = Drequire("game.NewDailyActive.NewDailyActiveItemInfoView"):create(self.m_itemId)
			PopupViewController:call("addPopupView", itemInfoView)
		end
	end
end

--class NewDailyActiveBoxCell
function NewDailyActiveBoxCell:create(itemId, sprType, index)
	local node = NewDailyActiveBoxCell.new()
	if (node:initNode(itemId, sprType, index)) then
		return node
	end
end

function NewDailyActiveBoxCell:initNode(itemId, sprType, index)
	local ccbUri = "NewDailyActiveBoxCell.ccbi"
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
		-- if CCCommonUtilsForLua:isFunOpenByKey("daily_crystal") then
		-- 	if index == 3 or index == 5 or index == 7 then
		-- 		local spr = CCLoadSprite:call("createSprite", "icon_longJingShop.png")
		-- 		spr:setAnchorPoint(cc.p(1, 0))
		-- 		spr:setPosition(cc.p(self.m_rewardSp:getContentSize().width, 0))
		-- 		spr:setScale(0.8)
		-- 		self.m_rewardSp:addChild(spr)
		-- 	end
		-- end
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
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	local state = info:getProperty("state")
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
	if (state == BOX_GET_REWARD) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("133192"))
		return
	end

	MyPrint("self.m_itemId", self.m_itemId)
	local boxInfoView = Drequire("game.NewDailyActive.NewDailyActiveBoxInfoView"):create(self.m_itemId, self:getTag())
	PopupViewController:call("addPopupView", boxInfoView)
end

function NewDailyActiveBoxCell:onEnter()
	local function callback1(pObj) self:updateInfo(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_BOX_INIT)
end

function NewDailyActiveBoxCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
end

function NewDailyActiveBoxCell:onCleanup()
	-- body
end

return NewDailyActiveView