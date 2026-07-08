local CELL_WIDTH = 400
local CELL_HEIGHT = 155
local CELL_WIDTH_HD = 400
local CELL_HEIGHT_HD = 155
local CELL_THEIGHT = 90
local MSG_AL_SCIENCE_PUSH = "msg_al_science_push"
local MSG_AL_SCIENCE_POINT = "msg_al_science_point"
local MSG_UPDATE_ALL_SC_DA = "msg_update_all_sc_da"
local MSG_SCIENCE_LACKOF_RESOURCE = "msg_science_lackof_resource"

local comOpenVec = {}
local isLockVec = {}

local AllianceScienceView = class("AllianceScienceView",
	function()
		return PopupBaseView:create() 
	end
)
AllianceScienceView.__index = AllianceScienceView

local AllScienceBigCell = class("AllScienceBigCell",
	function()
		return cc.Layer:create()
	end
)

local AllScienceCell = class("AllScienceCell",
	function()
		return cc.Layer:create() 
	end
)

function AllianceScienceView:create()
	local view = AllianceScienceView.new()
	if view:initView() then return view end
end

function AllianceScienceView:initView()
	if FunOpenController:isUnlock("alliance_science", true) and self:init(true, 0) then
		self:setIsHDPanel(true)

		CCLoadSprite:call("doResourceByCommonIndex", 5, true)
		CCLoadSprite:call("doResourceByCommonIndex", 7, true)
		CCLoadSprite:call("doResourceByCommonIndex", 11, true)
		CCLoadSprite:call("doResourceByCommonIndex", 502, true)
		CCLoadSprite:call("doResourceByCommonIndex", 513, true)

		local addHeight = self:getExtendHeight()
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local bgBatch = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
		bgBatch:setPositionY(-addHeight)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "AllianceScienceView_lua.ccbi"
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

		self.m_titleTxt:setString(getLang("115159"))

		GlobalData:call("shared"):setProperty("alscience_lackres", false)
		self.m_openItemId = -1
		self.m_listNode:setPositionY(self.m_listNode:getPositionY() - addHeight)

		local oldSize = self.m_listNode:getContentSize()
		self.m_listNode:setContentSize(cc.size(oldSize.width, oldSize.height + addHeight))

		self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_listNode:addChild(self.m_tableView)

		self.m_contrNameLabel:setString(getLang("115800"))

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local accPoint = allianceInfo:getProperty("accPoint")
		self.m_contrLabel:setString(CC_CMDITOA(accPoint))

		local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
		local IsHasData = scienceInfo:getProperty("IsHasData")
		if (IsHasData == false) then
			local cmd = require("game.command.ScienceDataInitCmd").create()
			cmd:send()
		end

		if (self.m_guideBtn) then
			CCCommonUtilsForLua:setButtonTitle(self.m_guideBtn, getLang("115837"))
			local rank = allianceInfo:getProperty("rank")
			--test
			--local rank = 4
			if (rank >= 4) then
				self.m_guideBtn:setVisible(true)
			else
				self.m_guideBtn:setVisible(false)
			end
		end

		return true
	end

	return false
end

function AllianceScienceView:updateInfo(obj)
	self.m_tableView:reloadData()
	local recCnt = ScienceController:call("getRecommendedSciCnt")
	if (recCnt > 0) then
		local vec = ScienceController:call("getFirstRecScienceIdPos")
		if (#vec > 1) then
			local totalH = self:getTotalH()
			local firstPos = self:getFirstPos(vec)
			MyPrint("firstPos", firstPos)
			if (firstPos < 0) then return end
			if (totalH < 1) then return end

			local listSize = self.m_listNode:getContentSize()
			if (firstPos <= listSize.height) then

			else
				local cellh = CELL_HEIGHT
				if (CCCommonUtilsForLua:isIosAndroidPad()) then
					cellh = CELL_HEIGHT_HD
				end

				if ((totalH - firstPos + cellh) <= listSize.height) then
					self.m_tableView:setContentOffset(ccp(0, 0))
				else
					local nowT = totalH - firstPos + cellh
					if (not CCCommonUtilsForLua:isIosAndroidPad()) then
						nowT = nowT + 20
					end

					self.m_tableView:setContentOffset(ccp(0, listSize.height - nowT))
				end
			end
		end
	end
end

function AllianceScienceView:updateInfoOnTouch(ref)
	self.m_tableView:reloadData()
end

function AllianceScienceView:resetOpenLockVec()
	local totalPoint = ScienceController:call("getTotalAllScPoints")
	comOpenVec = {}
	isLockVec = {}
	self.m_curList = {}

	local lockFloor = 0
	local aScienceFloorMap = ScienceController:call("getInstance"):getProperty("aScienceFloorMap")
	local allianceScienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	for index, vtable in ipairs4ScatteredT(aScienceFloorMap) do
		MyPrint("index", index)
		local info = allianceScienceMap[vtable[1]]
		local lockPoints = info:getProperty("lockPoints")
		if (lockPoints <= totalPoint) then
			self.m_curList[#self.m_curList + 1] = index
			comOpenVec[#comOpenVec + 1] = 1
			isLockVec[#isLockVec + 1]  = 0
			lockFloor = index
		end
	end

	lockFloor = lockFloor + 1

	if aScienceFloorMap[lockFloor] then
		self.m_curList[#self.m_curList + 1] = lockFloor
		comOpenVec[#comOpenVec + 1] = 0
		isLockVec[#isLockVec + 1] = 1
	end
end

function AllianceScienceView:updateOpenPanel(obj)
	local intObj = tolua.cast(obj, "CCInteger")
	if (obj and intObj) then
		self.m_openItemId = intObj:getValue()
	else
		self.m_openItemId = -1
	end
end

function AllianceScienceView:getTotalH()
	local ret = 0
	local fMap = ScienceController:call("getInstance"):getProperty("aScienceFloorMap")
	for i = 1, #comOpenVec do
		if (fMap[i]) then
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				ret = ret + 250
			else
				ret = ret + 90
			end

			if (comOpenVec[i] == 1) then
				if (CCCommonUtilsForLua:isIosAndroidPad()) then
					ret = ret + #fMap[i] * CELL_HEIGHT_HD
				else
					ret = ret + #fMap[i] * CELL_HEIGHT
				end
			end
		end
	end

	return ret
end

function AllianceScienceView:getFirstPos(vec)
	local ret = -1
	if #vec < 2 then return ret end
	local fMap = ScienceController:call("getInstance"):getProperty("aScienceFloorMap")
	if (fMap[vec[1]] == nil) then return ret end
	if (#(fMap[vec[1]]) < vec[2]) then return ret end

	for i = 1, #comOpenVec do
		if (i < vec[1]) then
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				ret = ret + 250
				ret = ret + #(fMap[i]) * CELL_HEIGHT_HD
			else
				ret = ret + 90
				ret = ret + #(fMap[i]) * CELL_HEIGHT
			end
		elseif (i == vec[1]) then
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				ret = ret + 250
				ret = ret + CELL_HEIGHT_HD * vec[2]
			else
				ret = ret + 90
				ret = ret + CELL_HEIGHT * vec[2]
			end
			break
		end
	end

	return ret
end

function AllianceScienceView:onEnter()
	UIComponent:call("showPopupView", 1)
	self:resetOpenLockVec()
	self:updateInfo()

	local function callback1(pObj) self:updatePoint(pObj) end
	local function callback2(pObj) self:updateInfoOnTouch(pObj) end
	local function callback3(pObj) self:updateOpenPanel(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_AL_SCIENCE_POINT)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_UPDATE_ALL_SC_DA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_SCIENCE_LACKOF_RESOURCE)

	local alscience_lackres = GlobalData:call("shared"):getProperty("alscience_lackres")
	local infoMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	if (alscience_lackres and self.m_openItemId ~= -1) then
		local info = infoMap[self.m_openItemId]
		local view = require("game.alliance.AllianceScienceDonateView"):create(self.m_openItemId)
		PopupViewController:addPopupView(view)

		local lowDonateNum = info:getProperty("lowDonateNum")
		if (lowDonateNum <= 0) then
			ScienceController:call("startDonateRefresh", self.m_openItemId)
		end
		GlobalData:call("shared"):setProperty("alscience_lackres", false)
	end
end

function AllianceScienceView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_AL_SCIENCE_POINT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_UPDATE_ALL_SC_DA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_SCIENCE_LACKOF_RESOURCE)
end

function AllianceScienceView:onCleanup()
	-- body
end

function AllianceScienceView:updatePoint(obj)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local accPoint = allianceInfo:getProperty("accPoint")
	self.m_contrLabel:setString(CC_CMDITOA(accPoint))
end

function AllianceScienceView:cellSizeForTable(table, idx)
	if (idx >= #self.m_curList) then return 0, 0 end

	if (comOpenVec[idx + 1] ~= 0) then
		local fMap = ScienceController:call("getInstance"):getProperty("aScienceFloorMap")
		local num = #(fMap[self.m_curList[idx + 1]])
		MyPrint("cellSizeForTable num is", num)
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			return 1536, CELL_THEIGHT + num * CELL_HEIGHT_HD
		end
		return 600, 90 + num * CELL_HEIGHT
	else
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			return 1536, CELL_THEIGHT
		end
		return 600, 90
	end 
end

function AllianceScienceView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_curList) then return end

	local cell = table:dequeueCell()
	if (idx == #self.m_curList - 1) then
		if cell then
			local node = cell:getChildByTag(666)
			if node then 
				node:setData(self.m_curList[idx + 1], comOpenVec[idx + 1], isLockVec[idx + 1], true)
			end
		else
			cell = cc.TableViewCell:create()
			local node = AllScienceBigCell:create(self.m_curList[idx + 1], comOpenVec[idx + 1], isLockVec[idx + 1], true)
			node:setTag(666)
			cell:addChild(node)
		end
	else
		if cell then
			local node = cell:getChildByTag(666)
			if node then 
				node:setData(self.m_curList[idx + 1], comOpenVec[idx + 1], isLockVec[idx + 1], false)
			end
		else
			cell = cc.TableViewCell:create()
			local node = AllScienceBigCell:create(self.m_curList[idx + 1], comOpenVec[idx + 1], isLockVec[idx + 1], false)
			node:setTag(666)
			cell:addChild(node)
		end
	end
		
	return cell
end

function AllianceScienceView:numberOfCellsInTableView(table)
	return #self.m_curList
end

function AllianceScienceView:onGuideClick()

	local serverType = PlayerInfoController:getServerType()
    if isCrossServerNow() and serverType == ServerType.SERVER_TERRITORIAL_WAR then
        -- 115869=跨服战场中无法使用此功能
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
        return
    end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local rank = allianceInfo:getProperty("rank")
	--test
	--local rank = 4
	if (rank >= 4) then
		-- local view = require("game.alliance.AllianceScienceClassView"):create()
		-- PopupViewController:addPopupInView(view)

		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("AllianceScienceClassView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	end
end

function AllianceScienceView:onTipBtnClick()
	if (not isIOS()) then
		GlobalData:call("shared"):setProperty("isBind", true)
	end
	FaqHelper:call("showSingleFAQ", "45205")
end

--------------AllScienceBigCell----------------

function AllScienceBigCell:create(itemId, _type, isLock, topLevel)
	local node = AllScienceBigCell.new()
	if node:initNode(itemId, _type, isLock, topLevel) then
		return node
	end
end

function AllScienceBigCell:initNode(itemId, _type, isLock, topLevel)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "AllScienceTCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)

	--self.m_floorLabel:setFntFile("Arial_Bold_Border.fnt")
	self:setData(itemId, _type, isLock, topLevel)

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

function AllScienceBigCell:setData(itemId, _type, isLock, topLevel)
	self.m_itemId = itemId or 0
	self.m_type = _type or 0
	self.m_topLevel = topLevel or false
	self.m_canTouch = true
	self.m_startY = 0

	local fMap = ScienceController:call("getInstance"):getProperty("aScienceFloorMap")
	local sidVec = fMap[itemId]
	local sid = sidVec[1]

	local allianceScienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = allianceScienceMap[sid]
	local tmpLock = false
	if (isLock == 1) then
		tmpLock = true
		local curPoint = ScienceController:call("getTotalAllScPoints")
		local lockPoints = info:getProperty("lockPoints")
		self.m_titleLabel:setString(getLang("115162", tostring(curPoint), tostring(lockPoints)))
	else
		self.m_titleLabel:setString("")
		if (self.m_topLevel) then
			local curPoint = ScienceController:call("getTotalAllScPoints")
			self.m_titleLabel:setString(getLang("115578", tostring(curPoint)))
		end
	end

	local floorWorlds = "R"
	floorWorlds = floorWorlds .. tostring(self.m_itemId)
	self.m_floorLabel:setString(floorWorlds)

	self.m_listNode:removeAllChildren()

	local curY = 0
	if (self.m_type == 0) then
		self.m_jiantouSpr:setRotation(0)
	else
		self.m_jiantouSpr:setRotation(90)
		for i = 1, #sidVec do
			local cell = AllScienceCell:create(self.m_itemId, sidVec[i], tmpLock)
			cell:setPosition(ccp(0, curY))
			self.m_listNode:addChild(cell)
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				curY = curY - CELL_HEIGHT_HD
			else
				curY = curY - CELL_HEIGHT
			end
		end
	end

	self.m_mainNode:setPositionY(90 + math.abs(curY))
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_mainNode:setPositionY(CELL_THEIGHT + math.abs(curY))
	end
end

function AllScienceBigCell:onTouchBegan(x, y)
	if (isTouchInside(self.m_myTouchNode, x, y)) then
		self.m_startY = y
		return true
	end

	return false
end

function AllScienceBigCell:onTouchEnded(x, y)
	local mv = y - self.m_startY
	if (math.abs(mv) > 20) then return end
	if (self.m_type == 0) then
		self.m_type = 1
		--doubt
		comOpenVec[self.m_itemId] = self.m_type
		self:onClickOpen(90)
		CCSafeNotificationCenter:postNotification(MSG_UPDATE_ALL_SC_DA)
	else
		self.m_type = 0
		comOpenVec[self.m_itemId] = self.m_type
		self:onClickOpen(0)
		CCSafeNotificationCenter:postNotification(MSG_UPDATE_ALL_SC_DA)
	end
end

function AllScienceBigCell:onClickOpen(rat)
	local rotateto = cc.RotateTo:create(0.2, rat)
	self.m_jiantouSpr:runAction(rotateto)
end

function AllScienceBigCell:onResetCanTouch()
	self.m_canTouch = true
end

----------------------AllScienceCell------------------------
function AllScienceCell:create(r_type, itemId, isLock)
	local node = AllScienceCell.new()
	if node:initNode(r_type, itemId, isLock) then
		return node
	end
end

function AllScienceCell:initNode(r_type, itemId, isLock)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "AllScienceCell_lua.ccbi"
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
	self:setScaleX(0.99)

	self.m_type = r_type or 0
	self.m_itemId = itemId or 0
	self.m_bLock = isLock or false
	self.m_startY = 0
	self.m_bOpen = false

	local allianceScienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = allianceScienceMap[self.m_itemId]
	local name = info:getProperty("name")
	self.m_nameLabel:setString(getLang(name))

	local icon = info:getProperty("icon") .. ".png"
	local iconSpr = CCLoadSprite:call("createSprite", icon)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 110, true)

	if (isLock) then
		CCCommonUtilsForLua:setSpriteGray(iconSpr, true)
	end

	self.m_iconNode:removeAllChildren()
	self.m_iconNode:addChild(iconSpr)

	self.m_researshLabel:setString(getLang("115165"))
	self.m_masterLabel:setString("Master")
	--self.m_masterLabel:setFntFile("Arial_Gradient.fnt")

	--todo CCStarBar
	local sumStars = info:getProperty("sumStars")
	self.m_starBar = CCStarBar:call("createStarBar", sumStars)
	self.m_starNode:addChild(tolua.cast(self.m_starBar, "cc.Node"))

	self.m_yesTouchNode:setVisible(false)
	self.m_masterLabel:setVisible(false)

	self.m_clipNode = CCClipNode:call("create", 500, 60)
	self.m_clipNode = tolua.cast(self.m_clipNode, "cc.Node")
	self.m_clipNode:setAnchorPoint(ccp(0, 0))
	self.m_clipBarNode:addChild(self.m_clipNode)

	self.m_timeBarAnimNode = cc.Node:create()
	self.m_clipBarNode:addChild(self.m_timeBarAnimNode)
	self.m_timeBarAnimNode:setPositionY(15)

	local bar = CCLoadSprite:call("createSprite", "Research_jindutiao1.png")
	bar:setAnchorPoint(ccp(0, 0))
	bar:setPosition(ccp(0, 0))
	self.m_clipNode:addChild(bar)

	local bar1 = CCLoadSprite:call("createSprite", "Research_jindutiao1.png")
	bar1:setFlipX(true)
	bar1:setAnchorPoint(ccp(0, 0))
	bar1:setPosition(ccp(272, 0))
	bar1:setScaleX(0.8)
	self.m_clipNode:addChild(bar1)
	if (self.m_recLabel) then
		self.m_recLabel:setString(getLang("115844"))
	end

	self:onUpdateInfo()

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

function AllScienceCell:scheduleUpdate()
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function AllScienceCell:unscheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function AllScienceCell:onEnter()
	local function callback1(pObj) self:onRefreshData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_AL_SCIENCE_PUSH)
	self:scheduleUpdate()
end

function AllScienceCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_AL_SCIENCE_PUSH)
	self:unscheduleUpdate()
end

function AllScienceCell:onCleanup()
	-- body
end

function AllScienceCell:onRefreshData(obj)
	local intObj = tolua.cast(obj, "CCInteger")
	if (obj and intObj) then
		local sid = intObj:getValue()
		if (sid == self.m_itemId) then
			self:onUpdateInfo(true)
		end
	end
end

function AllScienceCell:onUpdateInfo(isUpdate)
	--缺省参数false
	isUpdate = isUpdate or false

	local allianceScienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = allianceScienceMap[self.m_itemId]
	if (self.m_recNode) then
		local isRecommended = info:getProperty("isRecommended")
		if (isRecommended) then
			self.m_recNode:setVisible(true)
		else
			self.m_recNode:setVisible(false)
		end
	end

	local level = info:getProperty("level")
	self.m_lvLabel:setString(getLang("102272", tostring(level)))

	self.m_timeBarNode:setVisible(false)
	self.m_timeRotationBGSpr1:setVisible(false)
	self.m_timeRotationBGSpr2:setVisible(false)
	self.m_masterLabel:setVisible(false)

	self.m_starNode:setVisible(true)
	self.m_lvNode:setVisible(true)
	self.m_nameLabel:setVisible(true)

	if (not CCCommonUtilsForLua:isIosAndroidPad()) then
		setMaxScaleXByWidth(self.m_recLabel, 240)
	end

	local maxLv = info:getProperty("maxLv") --最大等级
	local curStar = info:getProperty("curStar")
	local currentPro = info:getProperty("currentPro")
	local finishTime = info:getProperty("finishTime")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	--test
	--level = maxLv
	if (level == maxLv) then
		self.m_masterLabel:setVisible(true)
		self.m_starNode:setVisible(false)
		self.m_starBar:call("setProgress", curStar, currentPro, true)
	else
		if (finishTime > worldTime) then
			--正在升级
			self.m_bOpen = true
			self.m_curLvLabel:setString(getLang("102272", tostring(level)))
			self.m_nextLvLabel:setString(getLang("102272", tostring(level + 1)))
			self.m_lvNode:setVisible(false)
			self.m_nameLabel:setVisible(false)
			self.m_starNode:setVisible(false)

			local tmpStart = "ShowFire_"
			local maxP = CELL_WIDTH / 3
			for i = 1, 5 do
				local path = tmpStart .. i
				local particle = ParticleController:call("createParticle", path, ccp(0, 0), maxP)
				self.m_timeBarAnimNode:addChild(particle, 100, 100 + i)
			end

			if (isUpdate) then
				self:playTouchSearchShowTimeBarAnim()
			else
				self.m_timeRotationBGSpr1:setVisible(true)
				self.m_timeRotationBGSpr2:setVisible(true)
				self.m_timeBarNode:setVisible(true)
				self:onEnterFrame(0)
			end
			self.m_starBar:call("setProgress", curStar, currentPro)
		else
			local needPro = info:getProperty("needPro")
			local sumStars = info:getProperty("sumStars")
			if (currentPro >= needPro and curStar == sumStars) then --捐满
				local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
				local allianceInfo = playerInfo:getProperty("allianceInfo")
				local rank = allianceInfo:getProperty("rank")
				if (rank >= 4) then --可以升级科技
					self.m_yesTouchNode:setVisible(true)
				end
				self.m_starBar:call("setProgress", curStar, currentPro, true)
			else
				if (self.m_bLock) then --锁状态
					local totalPoint = ScienceController:call("getTotalAllScPoints")
					local lockPoints = info:getProperty("lockPoints")
					if (lockPoints <= totalPoint) then --解锁
						self.m_bLock = false

						local icon = info:getProperty("icon") .. ".png"
						local iconStr = CCLoadSprite:call("createSprite", icon)
						CCCommonUtilsForLua:setSpriteMaxSize(icon, 130, true)
						self.m_iconNode:removeAllChildren()
						self.m_iconNode:addChild(icon)
					end
				else
					self.m_starBar:call("setProgress", curStar, currentPro)
				end
			end
		end
	end
end

function AllScienceCell:onEnterFrame(dt)
	if (self.m_bOpen) then
		local allianceScienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
		local info = allianceScienceMap[self.m_itemId]

		local curTime = GlobalData:call("shared"):call("getWorldTime")
		local finishTime = info:getProperty("finishTime")
		local researchTime = info:getProperty("researchTime")
		local lastTime = finishTime - curTime
		local sumTime = finishTime - researchTime
		if (lastTime > 0) then
			self.m_timeLabel:setString(format_time(lastTime))
			local pro = lastTime / sumTime
			self.m_clipNode:setContentSize(cc.size(CELL_WIDTH * pro, 60))

			for i = 1, 5 do
				local partanim = self.m_timeBarAnimNode:getChildByTag(100 + i)
				tolua.cast(partanim, "cc.ParticleSystemQuad")
				if (partanim) then
					partanim:setPosVar(ccp(CELL_WIDTH * pro / 2, 0))
					partanim:setPosition(ccp(CELL_WIDTH * pro / 2, -15))
				end
			end
		else
			self:unscheduleUpdate()
			self.m_bOpen = false
			self.m_clipNode:setContentSize(cc.size(0, 60))
			self.m_timeBarAnimNode:removeAllChildren()
		end
	end
end

function AllScienceCell:onTouchBegan(x, y)
	self.m_startY = y
	if (isTouchInside(self.m_yesTouchNode, x, y)) then
		self.m_yesTouchNode:setScale(1.2)
		return true
	end

	if (isTouchInside(self.m_touchNode, x, y)) then
		return true
	end

	return false
end

function AllScienceCell:onTouchEnded(x, y)
	local mv = y - self.m_startY
	if (math.abs(mv) > 20) then
		self.m_yesTouchNode:setScale(1.0)
		return
	end

	if (self.m_bLock) then
		self.m_yesTouchNode:setScale(1.0)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115806"))
		return
	end

	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = sMap[self.m_itemId]
	if (self.m_yesTouchNode:isVisible() and isTouchInside(self.m_yesTouchNode, x, y)) then
		self.m_yesTouchNode:setScale(1.0)

		if (ScienceController:call("startResearchAllSc", self.m_itemId)) then
			local particle1 = ParticleController:call("createParticle", "UIGlow_1")
			self.m_yesTouchNode:addChild(particle1, 99, 1000)
			local particle2 = ParticleController:call("createParticle", "UIGlow_2")
			self.m_yesTouchNode:addChild(particle2, 99, 1001)
			particle1:setPosition(25, 25)
			particle2:setPosition(25, 25)

			local pActionOne = cc.ScaleTo:create(0.2, 0.1)
			local function callback() self:playTouchSearchAnim() end
			local func = cc.CallFunc:create(callback)
			local action = cc.Sequence:create(pActionOne, func)
			self.m_yesTouchNode:runAction(action)
		end
	else
		self.m_yesTouchNode:setScale(1.0)
		CCSafeNotificationCenter:postNotification(MSG_SCIENCE_LACKOF_RESOURCE, CCInteger:create(self.m_itemId))
		local view = require("game.alliance.AllianceScienceDonateView"):create(self.m_itemId)
		PopupViewController:addPopupView(view)

		local lowDonateNum = info:getProperty("lowDonateNum")
		if (lowDonateNum <= 0) then
			ScienceController:call("startDonateRefresh", self.m_itemId)
		end
	end
end

function AllScienceCell:playTouchSearchAnim()
	self.m_yesTouchNode:setVisible(false)
	self.m_yesTouchNode:removeChildByTag(1000)
	self.m_yesTouchNode:removeChildByTag(1001)
end

function AllScienceCell:playTouchSearchShowTimeBarAnim()
	self.m_timeRotationBGSpr2:setVisible(true)
	self.m_timeRotationBGSpr1:setVisible(true)
	self.m_timeRotationBGSpr1:setRotation(-90)

	local iconRotate = cc.RotateTo:create(0.3, 0)
	self.m_timeRotationBGSpr1:runAction(iconRotate)
	self.m_timeBarNode:setVisible(true)

	local fadeinAction = cc.FadeIn:create(0.2)
	local delay = cc.DelayTime:create(0.3)
	local function callback() self:playTouchSearchShowTimeBarAnimFinish() end
	local func = cc.CallFunc:create(callback)
	local seq = cc.Sequence:create(delay, fadeinAction, func)
	self.m_timeBarNode:runAction(seq)
end

function AllScienceCell:playTouchSearchShowTimeBarAnimFinish()
	self:unscheduleUpdate()
	self:scheduleUpdate()
end

return AllianceScienceView