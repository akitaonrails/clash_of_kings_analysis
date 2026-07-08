local JoinAllianceView = class("JoinAllianceView",
	function()
		return PopupBaseView:create()
	end
)

JoinAllianceView.__index = JoinAllianceView

local JoinAlliaceCell = class("JoinAlliaceCell",
	function()
		return cc.Layer:create()
	end
)
JoinAlliaceCell.__index = JoinAlliaceCell

local OPEN_DEFAULT = 0
local OPEN_LIST = 1

local MSG_INVITES_DATA = "msg_invites_data"
local MSG_ALERT_ALLIANCE_VIEW_CLOSE = "msg_alert_alliance_view_close"
local MSG_ON_SHAKE = "msg_on_shake"


------------------------JoinAllianceView Start------------------------
function JoinAllianceView:create(operateAreaHeight, openType, isRollType, isBlack)
	local view = JoinAllianceView.new()
	if (view:initView(operateAreaHeight, openType, isRollType, isBlack)) then
		return view
	end
end

function JoinAllianceView:initView(operateAreaHeight, openType, isRollType, isBlack)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		self.m_operateAreaHeight = operateAreaHeight
		self.isRecommendView = true
		self.m_total_receive = 0
		self.cellTouchIdx = -1
		self.m_type = openType or OPEN_DEFAULT
		self.m_isRollType = isRollType or false
		self.m_isBlack = isBlack or true

		--todo AllianceManager
		--clear allianceList
		AllianceManager:call("getInstance"):setProperty("allianceList", {} )

		CCLoadSprite:call("doResourceByCommonIndex", 7, true)
		CCLoadSprite:call("doResourceByCommonIndex", 205, true)
		CCLoadSprite:call("doResourceByCommonIndex", 307, true)

		local addHeight = self:getExtendHeight()
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local bgNode = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
		bgNode:setPositionY(bgNode:getPositionY() - addHeight)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "JoinAllianceCCB_lua.ccbi"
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
		self:setContentSize(node:getContentSize())
		self:addLoadingAni()

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		if playerInfo:call("isInAlliance") then
			self.m_bottomNode:setVisible(false)

			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				addHeight = addHeight + 190
			else
				addHeight = addHeight + 90
			end
		end

		local listSize = self.m_allianceList:getContentSize()
		self.m_allianceList:setPositionY(self.m_allianceList:getPositionY() - addHeight)
		self.m_allianceList:setContentSize(cc.size(listSize.width, listSize.height + addHeight))

		self.allianceArray = CCArray:create()
		self.allianceArray:retain()

		self.m_tableView = cc.TableView:create(self.m_allianceList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellHighlight(tab, cell) end, cc.TABLECELL_HIGHLIGHT)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_allianceList:addChild(self.m_tableView)

		local sprite9 = CCLoadSprite:call("createScale9Sprite", "world_title_3.png")
		local s = cc.size(420, 45)
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			s = self.m_searchNode:getContentSize()
		end

		self.m_editBox = CCEditBox:create(s, sprite9)
		self.m_editBox:setAnchorPoint(ccp(0, 0.5))
		self.m_editBox:setFontSize(20)

		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_editBox:setAnchorPoint(ccp(0, 0))
			self.m_editBox:setFontSize(40)
		end

		self.m_editBox:setPlaceHolder("")
		self.m_editBox:setMaxLength(512)
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_editBox:setMaxLength(1024)
		end

		self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
		self.m_editBox:setInputFlag(3)
		self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
		self.m_editBox:setPosition(ccp(0, 0))
		self.m_searchNode:addChild(self.m_editBox)

		self:setPositionY(self:getPositionY() + addHeight)

		CCCommonUtilsForLua:setButtonTitle(self.m_btnSearch, getLang("115013"))

		local btnStr = ""
		local alliance_cost_k5 = GlobalData:call("shared"):getProperty("alliance_cost_k5")
		local alliance_cost_k6 = GlobalData:call("shared"):getProperty("alliance_cost_k6")
		local alliance_cost_k8 = GlobalData:call("shared"):getProperty("alliance_cost_k8")
		local mainCityLv = FunBuildController:call("getMainCityLv")
		if (mainCityLv < alliance_cost_k8) then
			self.m_btnAlliance:setEnabled(false)
			btnStr = btnStr .. tostring(alliance_cost_k5) .. "&" .. getLang("115515", alliance_cost_k8)
			self.m_iconGold:setVisible(true)
		elseif (mainCityLv >= alliance_cost_k8 and mainCityLv < alliance_cost_k6 ) then
			self.m_btnAlliance:setEnabled(true)
			self.m_iconGold:setVisible(true)
			btnStr = btnStr .. tostring(alliance_cost_k5) .. "/" .. getLang("115241", alliance_cost_k6)
		else
			self.m_btnAlliance:setEnabled(true)
			btnStr = getLang("115062")
			self.m_iconGold:setVisible(false)
			self.m_createBtnCost:setPositionX(self.m_createBtnCost:getPositionX() + 70)
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				self.m_createBtnCost:setPositionX(self.m_createBtnCost:getPositionX() + 40)
			end
		end

		self.m_createBtnCost:setString(btnStr)
		self.m_allianceBtnTitle:setString(getLang("115007"))

		if (playerInfo:call("isInAlliance") or self.m_type == OPEN_LIST) then
			self.m_btnAlliance:setVisible(false)
		end

		self.m_buttonNode:setPositionY(self.m_buttonNode:getPositionY() - 2 * addHeight)

		for i = 1, 4 do
			local particle = ParticleController:call("createParticle", "UiFire_" .. i)
			self.m_fireNode1:addChild(particle)

			local particle1 = ParticleController:call("createParticle", "UiFire_" .. i)
			self.m_fireNode2:addChild(particle1)
		end

		local tempType = 0
		local isfirstInOneLogin = GlobalData:call("shared"):getProperty("isfirstInOneLogin")
		local isChatView = playerInfo:getProperty("isChatView")
		local isInAlliance = playerInfo:call("isInAlliance")
		if (isfirstInOneLogin == 1 and (not isChatView) and (not isInAlliance)) then
			local isPayFlag = playerInfo:getProperty("isPayFlag")
			if (not (isPayFlag and mainCityLv > alliance_cost_k8)) then
				--have pay or changeServer
				tempType = 2
			end
		end

		AllianceManager:call("getInstance"):setProperty("needRefresh", false)

		--todo GetAllianceListCmd
		local cmd = require("game.command.GetAllianceListCmd").create("", 1, tempType)
		cmd:send()

		self.currentPage = 0
		self.m_first = true

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

  		local function touchHandle( eventType, x, y )
			MyPrint("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		return true
	end

	return false
end

function JoinAllianceView:pageChange()
	self.currentPage = 1
	self:addLoadingAni()

	local cmd = require("game.command.GetAllianceListCmd").create("", self.currentPage)
	cmd:send()
end

function JoinAllianceView:updateAlliances(params)
	self:removeLoadingAni()

	local arr = tolua.cast(params:objectForKey("list"), "CCArray")
	if (not arr) then return end

	self.m_total_receive = params:valueForKey("total"):intValue()
	self.allianceArray:removeAllObjects()

	local maxAlliancePage = math.floor(self.m_total_receive / 20 + (self.m_total_receive % 20 == 0 and 0 or 1))
	AllianceManager:call("getInstance"):setProperty("maxAlliancePage", maxAlliancePage)

	local num = arr:count()
	for i = 0, num - 1 do
		local dicAlliance = tolua.cast(arr:objectAtIndex(i), "CCDictionary")
		if dicAlliance then
			local alliance = AllianceInfo:call("create")
			alliance:call("updateAllianceInfo", dicAlliance)

			if (i == 0) then
				local uid = alliance:getProperty("uid")
				AllianceManager:call("getInstance"):call("setrecommendAid", uid)
			end

			local recruit = alliance:getProperty("recruit")
			if (recruit == 0) then
				MyPrint("OKKKK")
			end

			self.allianceArray:addObject(alliance)
		end
	end

	--搜索无结果处理
	if (self.m_total_receive == 0) then
		local noResult = CCLabel:create()
		noResult:setFontSize(30)
		noResult:setDimensions(400, 0)

		local listSize = self.m_allianceList:getContentSize()
		noResult:setPosition(listSize.width / 2, listSize.height / 2)
		noResult:setString(getLang("115204"))

		if (CCCommonUtilsForLua:call("isFlip")) then
			noResult:setScaleX(-1)
		end
		self.m_allianceList:addChild(noResult, 10, 404)
	else
		self.m_allianceList:removeChildByTag(404)
	end

	self.m_tableView:reloadData()
end

function JoinAllianceView:createAlliacne()
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if (serverType >= ServerType.SERVER_BATTLE_FIELD) then
		YesNoDialog:call("show", getLang("138064"))
		return
	end

	if (CCCommonUtilsForLua:call("isKuaFuWangZhan")) then
		YesNoDialog:call("show", getLang("170048"))
		return
	end

	--todo 
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("CreateAllianceView"), "name")
    dict:setObject(CCString:create("11"), "operateAreaHeight")
    LuaController:call("openPopViewInLua", dict)
end

function JoinAllianceView:onSearchClick()
	local key = self.m_editBox:getText()
	if key == "" then return end

	self.m_allianceList:removeChildByTag(404)
	self:addLoadingAni()
	self.isRecommendView = false

	local cmd = require("game.command.GetAllianceListCmd").create(key, 1, 1)
	cmd:send()
end

function JoinAllianceView:onEnter()
	ShakeController:call("addAccelerometer")
	
	local havePopup = false
	local isfirstInOneLogin = GlobalData:call("shared"):getProperty("isfirstInOneLogin")
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isChatView = playerInfo:getProperty("isChatView")
	local isInAlliance = playerInfo:call("isInAlliance")
	if (isfirstInOneLogin == 1 and (not isChatView) and isInAlliance) then
		local _type = 0
		local isPayFlag = playerInfo:getProperty("isPayFlag")
		local mainCityLv = FunBuildController:call("getMainCityLv")
		local alliance_cost_k8 = GlobalData:call("shared"):getProperty("alliance_cost_k8")
		if (isPayFlag and mainCityLv > alliance_cost_k8) then
			_type = 1
		end

		--todo AddAllianceTipsView
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("AddAllianceTipsView"), "name")
	    dict:setObject(CCString:create(tostring(_type)), "type")
	    LuaController:call("openPopViewInLua", dict)

	    havePopup = true
	    GlobalData:call("shared"):setProperty("isfirstInOneLogin", 0)
	end

	local canShakeAlliance = self:canShakeAlliance()
	local isOpenInMainUI = AllianceManager:call("getInstance"):call("getisOpenInMainUI")
	if ( (not havePop) and (not isInAlliance) and canShakeAlliance and isOpenInMainUI ) then
		local worldTime = GlobalData:call("shared"):call("getWorldTime") 
		worldTime = worldTime * 1000
		worldTime = GlobalData:call("shared"):call("renewTime", worldTime)

		local time = worldTime + 1000 * 60
		CCCommonUtilsForLua:call("flySystemUpdateHint", time, true, getLang("115550"), FlyHintType.FLY_HINT_SHAKEALLIANCE)
	end

	local needRefresh = AllianceManager:call("getInstance"):getProperty("needRefresh")
	if (needRefresh) then
		self:addLoadingAni()

		local cmd = require("game.command.GetAllianceListCmd").create("", 1, 0)
		cmd:send()
	end

	if isInAlliance then
		self:setTitleName(getLang("138062"))
	else
		self:setTitleName(getLang("115008"))
	end

	if self.m_isRollType then
		if self.isBlack then
			self:setTitleName(getLang("115850"))
		else
			self:setTitleName(getLang("115849"))
		end
	end

	local function callback1(pObj) self:updateAlliances(pObj) end
	local function callback2(pObj) self:showAlliance(pObj) end
	local function callback3(pObj) self:onAllianceShake(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_INVITES_DATA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_ALERT_ALLIANCE_VIEW_CLOSE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_ON_SHAKE)
end

function JoinAllianceView:onExit()
	AllianceManager:call("getInstance"):call("setisOpenInMainUI", false)
	CCSafeNotificationCenter:postNotification("remove_hint")

	local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
	if not isInWorld then
		ShakeController:call("removeAccelerometer")
	end

	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_INVITES_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ALERT_ALLIANCE_VIEW_CLOSE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ON_SHAKE)

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	playerInfo:setProperty("isChatView", false)
end

function JoinAllianceView:canShakeAlliance()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if (playerInfo:call("isInAlliance")) then return false end

	local shakeAllianceFlag = GlobalData:call("shared"):getProperty("shakeAllianceFlag")
	if (shakeAllianceFlag == 0) then return false end

	return true
end

function JoinAllianceView:onAllianceShake(pObj)
	if (not self:canShakeAlliance()) then return end

	--todo 
	local shakeVec = ShakeController:call("getInstance"):getProperty("m_shakeAllianceVec") 
	if (#shakeVec == 0) then
		local page = CCUserDefault:sharedUserDefault():getIntegerForKey("shakeAlliancePage", 0)
		page = page + 1

		local cmd = require("game.command.GetAllianceListCmd").CreateAllianceView("", page, 2)
		cmd:send()
	end

	if (#shakeVec > 0) then
		--todo
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("IFAllianceShakeLayer"), "name")
	    LuaController:call("openPopViewInLua", dict)
	end
end

function JoinAllianceView:shakeDataBack(params)
	local arr = tolua.cast(params:objectForKey("list"), "CCArray")
	if not arr then return end

	local total_receive = params:valueForKey("total"):intValue()
	ShakeController:call("getInstance"):setProperty("m_shakeAllianceVec", {})

	local num = arr:count()
	local allianceArr = {}

	for i = 0, num - 1 do
		local dicAlliance = tolua.cast(arr:objectAtIndex(i), "CCDictionary")
		local alliance = AllianceInfo:call("create")
		alliance:call("updateAllianceInfo", dicAlliance)
		allianceArr[#allianceArr + 1] = alliance
	end

	ShakeController:call("getInstance"):setProperty("m_shakeAllianceVec", allianceArr)
end

function JoinAllianceView:showAlliance(pObj)
	self.m_allianceList:setVisible(true)
end

function JoinAllianceView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function JoinAllianceView:onTouchEnded(x, y)
	local offsetY = self.m_tableView.getContentOffset().y
	if (self.isRecommendView and (offsetY > 30) and (self.m_total_receive ~= 0)) then
		self:addLoadingAni()
		self.m_tableView:setBounceable(false)

		--doubt delay 0
		self:callMore()
	end

	if (self.cellTouchIdx ~= -1) then
		local cell = self.m_tableView:cellAtIndex(self.cellTouchIdx)
		if cell then
			local node = cell:getChildByTag(666) 
			if node then node:unHighlight() end
		end
		cellTouchIdx = -1
	end

	if (isTouchInside(self.m_btnAlliance, x, y) and (not self.m_btnAlliance:isEnabled())) then
		local alliance_cost_k8 = GlobalData:call("shared"):getProperty("alliance_cost_k8")
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115506", tostring(alliance_cost_k8)), 3, 0, true)
	end
end

function JoinAllianceView:onTouchMoved(x, y)
	local count = self.allianceArray:count()
	if (count == 0) then return end

	local offsetY = self.m_tableView:getContentOffset().y
	if (offsetY > 0) then
		local a = self.m_tableView:getContentSize().height
		local b = self.m_tableView:getParent():getContentSize().height
		offsetY = (b - a > 0) and (b - a) or 0
		offsetY = offsetY + (y - self.m_touchPoint.y) / 5
		self.m_tableView:setContentOffset(ccp(0, offsetY))
	end

	local cell = self.m_tableView:cellAtIndex(count)
	if ((offsetY > 0) and self.isRecommendView and cell) then
		local node = cell:getChildByTag(666)
		if node then
			local txt = node:getChildByTag(222)
			tolua.cast(txt, "CCLabelIF")
			if (offsetY > 30) then
				txt:call("setString", getLang("105318"))
			else
				txt:call("setString", getLang("115189"))
			end
		end
	end
end

function JoinAllianceView:callMore()
	self.m_tableView:setBounceable(true)

	local count = self.allianceArray:count()
	local nextPage = math.ceil(count / 10) + 1

	local cmd = require("game.command.GetAllianceListCmd").create("", nextPage, 0)
	cmd:send()
end

function JoinAllianceView:getMoreInfo(params)
	self:removeLoadingAni()

	if not params then return end

	self.m_total_receive = params:valueForKey("total"):intValue()
	if (self.m_total_receive == 0) then
		self.m_tableView:reloadData()
		self.m_tableView:setContentOffset(ccp(0, 0))
		return
	end

	local arr = tolua.cast(params:objectForKey("list"), "CCArray")
	if not arr then return end

	local num = arr:count()
	for i = 0, num - 1 do
		local dicAlliance = tolua.cast(arr:objectAtIndex(i), "CCDictionary")
		if dicAlliance then
			local alliance = AllianceInfo:call("create")
			alliance:call("updateAllianceInfo", dicAlliance)
			self.allianceArray:addObject(alliance)
		end
	end

	local curMinOffsetY = self.m_tableView:minContainerOffset().y
	self.m_tableView:reloadData()

	local newMinOffsetY = self.m_tableView:minContainerOffset().y
	self.m_tableView:setContentOffset(ccp(0, newMinOffsetY - curMinOffsetY))
	self.m_tableView:setContentOffsetInDuration(ccp(0, newMinOffsetY - curMinOffsetY + 200), 0.5)
end

function JoinAllianceView:getDataToServer(page)
	local key = self.m_editBox:getText()
	if (key ~= "") then return end

	local num = self.allianceArray:count()
	local current = math.floor(num / 20 + (num % 20 == 0 and 0 or 1))
	local maxAlliancePage = AllianceManager:call("getInstance"):getProperty("maxAlliancePage")
	if (current >= maxAlliancePage) then return end

	current = current + 1
	self.currentPage = current
	self:addLoadingAni()

	local cmd = require("game.command.GetAllianceListCmd").create("", current, 0)
	cmd:send()
end

function JoinAllianceView:cellSizeForTable(table, idx)
	local count = self.allianceArray:count()
	if (count == 0) then return 0, 0 end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then return 1500, 450 end
	return 610, 220
end

function JoinAllianceView:tableCellAtIndex(table, idx)
	local count = self.allianceArray:count()
	if count == 0 then return end

	if (idx > count) then return end

	local cell = table:dequeueCell()
	local allianceInfo = self.allianceArray:objectAtIndex(idx)
	local node = nil
	if cell then
		node = cell:getChildByTag(666)
		node:updateAllianceInfo(allianceInfo, self.m_type, self.m_isRollType, self.m_isBlack)
	else
		local cell = cc.TableViewCell:create()
		node = JoinAlliaceCell:create(allianceInfo, self.m_allianceList, self.m_type, self.m_isRollType, self.m_isBlack)
		node:setTag(666)
		cell:addChild(node)
	end

	if (node:getChildByTag(111)) then 
		node:getChildByTag(111):setVisible(true) --ccb
	end

	if (node:getChildByTag(222)) then 
		node:getChildByTag(222):setVisible(false) --get more Label
	end

	if (idx == count and self.isRecommendView) then
		if (cell == nil) then
			node = JoinAlliaceCell:create(nil, self.m_type, self.m_isRollType, self.m_isBlack)
			cell = cc.TableViewCell:create()
			node:setTag(666)
			cell:addChild(node)
		end

		node:updateAllianceInfo(nil, self.m_type, self.m_isRollType, self.m_isBlack)

		if (cell:getChildByTag(111)) then
			cell:getChildByTag(111):setVisible(false) --ccb
		end

		if (cell:getChildByTag(222)) then
			cell:getChildByTag(222):setVisible(true) --get more Label
		end

		if (self.m_total_receive == 0) then
			if (cell:getChildByTag(222)) then
				cell:getChildByTag(222):setVisible(false) --get more Label
			end
		end
	end

	return cell
end

function JoinAllianceView:numberOfCellsInTableView(table)
	local count = self.allianceArray:count()
	if (self.isRecommendView) then
		return count + 1
	else
		return count
	end
end

function JoinAllianceView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.m_allianceList:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.m_allianceList:addChild(self.m_loadingIcon, 1000000)
end

function JoinAllianceView:removeLoadingAni()
	if (self.m_loadingIcon) then
		self.m_allianceList:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function JoinAllianceView:tableCellHighlight(table, cell)
	local node = cell:getChildByTag(666)
	if node then node:setHighlight() end
	self.cellTouchIdx = cell:getIdx()
end

------------------------JoinAllianceView End------------------------



------------------------JoinAlliaceCell Start------------------------
function JoinAlliaceCell:updateAllianceInfo(info, openType, isRollType, isBlack)
	self.m_cellType = openType
	self.m_info = info
	self.m_isBlack = isBlack
	self.m_isRollType = isRollType

	if (not self.m_info) then return end

	local name = self.m_info:getProperty("name")
	local shortName = self.m_info:getProperty("shortName")
	local str = "(" .. shortName .. ")" .. name
	if (self.m_allianceTxt) then self.m_allianceTxt:setString(str) end
	if (self.m_allianceNumTxt) then
		local currentNum = self.m_info:getProperty("currentNum")
		local maxNum = self.m_info:getProperty("maxNum")
		self.m_allianceNumTxt:setString(string.format("%d/%d", currentNum, maxNum))
	end

	local totalForce = self.m_info:getProperty("totalForce")
	local str = CC_CMDITOA(totalForce)
	if (self.m_forceTxt) then self.m_forceTxt:setString(str) end
	self.m_allianceIcon:removeAllChildren()

	local icon = self.m_info:call("getAllianceIcon")
	local flag = AllianceFlagPar:call("create", icon)
	flag = tolua.cast(flag, "cc.Node")
	self.m_allianceIcon:addChild(flag, 0, 444)

	local language = self.m_info:getProperty("language")
	if (language == "") then language = "115600" end
	if (self.m_language) then self.m_language:setString(getLang(language)) end

	self.m_appNode:setVisible(false)
	self.bntRevoke:setVisible(false)
	self.m_btnJoin:setVisible(false)
	self.m_applyBtn:setVisible(false)
	self.m_language:setVisible(true)

	self.bntRevoke:setEnabled(false)
	self.m_applyBtn:setEnabled(false)
	self.m_btnJoin:setEnabled(false)

	local isApplied = self.m_info:getProperty("isApplied")
	if isApplied then
		self.m_appNode:setVisible(true)
		self.m_language:setVisible(false)
	end

	self.m_RestrictIcon:removeAllChildren()

	local powerRestriction = self.m_info:getProperty("powerRestriction")
	local castleRestriction = self.m_info:getProperty("castleRestriction")
	if (powerRestriction ~= 0 or castleRestriction ~= 0) then
		local recruit = self.m_info:getProperty("recruit")
		if (recruit == 0) then
			local spr = CCLoadSprite:call("createSprite", "Alliance_Restriction.png")
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				spr:setScale(2)
			end

			self.m_RestrictIcon:addChild(spr)
		end
	end
end

function JoinAlliaceCell:create(info, touchNode, openType, isRollType, isBlack)
	local node = JoinAlliaceCell.new()
	if node:initNode(info, touchNode, openType, isRollType, isBlack) then 
		return node 
	end
end

function JoinAlliaceCell:initNode(info, touchNode, openType, isRollType, isBlack)
	self.m_info = info
	self.m_touchNode = touchNode
	self.m_cellType = openType
	self.m_isRollType = isRollType
	self.m_isBlack = isBlack

	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	CCLoadSprite:call("doResourceByCommonIndex", 205, true)

	local proxy = cc.CCBProxy:create()
	local ccbUri = "JoinAllianceCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	node:setTag(111)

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

	self.m_allianceTxt = CCLabel:create("", 24)
	self.m_allianceTxt:setColor(self.m_nameTxt:getColor())
	self.m_allianceTxt:setFontSize(self.m_nameTxt:getFontSize())
	self.m_allianceTxt:setAnchorPoint(self.m_nameTxt:getAnchorPoint())
	self.m_allianceTxt:setPosition(self.m_nameTxt:getPosition())
	self.m_nameTxt:getParent():addChild(self.m_allianceTxt)

	CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("115019"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnJoin, getLang("115020"))
	CCCommonUtilsForLua:setButtonTitle(self.bntRevoke, getLang("115021"))
	self.m_appTxt:setString(getLang("115056"))

	local moreInfo = CCLabelIF:call("create1", getLang("115189"))
	moreInfo:call("setColor", cc.c3b(0,203,36))
	
	if CCCommonUtilsForLua:isIosAndroidPad() then
		moreInfo:call("setFontSize", 52)

		tolua.cast(moreInfo, "cc.Node")
		moreInfo:setPosition(760, 40)
	else
		moreInfo:call("setFontSize", 26)

		tolua.cast(moreInfo, "cc.Node")
		moreInfo:setPosition(305, 20)
	end
	
	moreInfo:setTag(222)
	self:addChild(moreInfo)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
		MyPrint("touchHandle", eventType, x, y)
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

function JoinAlliaceCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x, y)
	if (self.m_touchNode and isTouchInside(self.m_touchNode, x, y)) then
		return true
	end

	return false
end

function JoinAlliaceCell:onTouchEnded(x, y)
	local inside1 = isTouchInside(self.m_touchNode, x, y)
	local inside2 = isTouchInside(self.m_clickNode, x, y)
	local move = math.abs(self.m_touchPos.y - y)
	if (self.m_touchNode and inside1 and inside2 and (move < 30) and self.m_info) then
		SoundController:call("playEffects", Music_Sfx_click_button)

		local allianceInfoView = require("game.alliance.CheckAllianceInfoView"):create(self.m_info, OPEN_DEFAULT, self.m_isRollType, false, self.m_isBlack)
		PopupViewController:call("addPopupInView", allianceInfoView)
		AllianceManager:call("setjoinType", 3)
	end
end

function JoinAlliaceCell:onEnter()
	self:updateAllianceInfo(self.m_info, self.m_cellType, self.m_isRollType, self.m_isBlack)
end

function JoinAlliaceCell:onExit()
	-- body
end

function JoinAlliaceCell:onViewClick()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInfoView"), "name")
    dict:setObject(self.m_info, "info")
    dict:setObject(CCString:create("true"), "bRef")
    LuaController:call("openPopViewInLua", dict) 
end

function JoinAlliaceCell:onJoinClick()
	--todo ApplyAllianceCmd
	local uid = self.m_info:getProperty("uid")
	local cmd = require("game.command.ApplyAllianceCmd").create(uid)
	cmd:send()
end

function JoinAlliaceCell:onApplyClick()
	local uid = self.m_info:getProperty("uid")
	local cmd = require("game.command.ApplyAllianceCmd").create(uid)
	cmd:send() 
end

function JoinAlliaceCell:onRevokeClick()
	--todo CancelAllianceApplyCmd
	local uid = self.m_info:getProperty("uid")
	local cmd = require("game.command.CancelAllianceApplyCmd").create(uid)
	cmd:send()
end

function JoinAlliaceCell:success()
	self:updateAllianceInfo(self.m_info, self.m_cellType, self.m_isRollType, self.m_isBlack)


	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local allianceName = allianceInfo:getProperty("name")
	YesNoDialog:call("showVariableTitle", getLang("115023", allianceName), nil, getLang("115022"))
end

function JoinAlliaceCell:cancelApply()
	self.m_info:setProperty("isApplied", false)
	self:updateAllianceInfo(self.m_info, self.m_cellType, self.m_isRollType, self.m_isBlack)
end

function JoinAlliaceCell:joinSuccess()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local allianceName = allianceInfo:getProperty("name")
	local function callback() self:joinLater() end
	local callfunc = cc.CallFunc:create(callback)
	YesNoDialog:call("showVariableTitle", getLang("115024", allianceName), callfunc, getLang("confirm"))
end

function JoinAlliaceCell:joinLater()
	PopupViewController:call("removeAllPopupView")

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")

	local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceInfoView"), "name")
    dict:setObject(allianceInfo, "info")
    dict:setObject(CCString:create("false"), "bRef")
    LuaController:call("openPopViewInLua", dict) 
end

function JoinAlliaceCell:setHighlight()
	if (not self:getChildByTag(111):isVisible()) then return end
	self.m_bg:setColor(cc.c3b(128, 128, 128))
	self.m_allianceIcon:getChildByTag(444):getChildByTag(444):setColor(cc.c3b(128, 128, 128))
end

function JoinAlliaceCell:unHighlight()
	if (not self:getChildByTag(111):isVisible()) then return end
	self.m_bg:setColor(cc.c3b(255, 255, 255))
	self.m_allianceIcon:getChildByTag(444):getChildByTag(444):setColor(cc.c3b(255, 255, 255))
end

------------------------JoinAlliaceCell End------------------------
return JoinAllianceView