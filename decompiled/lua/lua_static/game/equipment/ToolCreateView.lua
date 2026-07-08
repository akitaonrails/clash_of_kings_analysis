local ToolCreateWaitNodeSize = 96

local MSG_BUY_CONFIRM_OK = "buy.confirm.ok"

local ToolCreateView = class("ToolCreateView",
	function()
		return PopupBaseView:create() 
	end
)
ToolCreateView.__index = ToolCreateView

ToolCreateViewOwner = ToolCreateViewOwner or {}
ccb["ToolCreateViewOwner"] = ToolCreateViewOwner

local ToolCreateViewCell = class("ToolCreateViewCell",
	function()
		return cc.Node:create()
	end
)
ToolCreateViewCell.__index = ToolCreateViewCell

local toolView
local toolViewOpen = false

function ToolCreateView:create()
	toolView = ToolCreateView.new()
	if (toolView:initView()) then return toolView end
end
function ToolCreateView:initView()
	if FunOpenController:isUnlock("fun_materials", true) and (self:init(true, 0)) then
		self:setIsHDPanel(true)
		self:showArcModel()

		CCLoadSprite:call("doResourceByCommonIndex", 4, true)
		CCLoadSprite:call("doResourceByCommonIndex", 11, true)

		local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_WORKSHOP)
		if (buildId == 0) then return false end

		self.m_buildId = buildId
		self.startPt = ccp(0, 0)
		self.ipadlike = CCCommonUtilsForLua:isIosAndroidPad()
		self.waitCell = {}
		self.m_canUse = {}
		self.m_toolNodeVec = {}
		self.m_makeTools = {}

		local proxy = cc.CCBProxy:create()
		local ccbUri = "ToolCreateView_lua.ccbi"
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

	    local extH = self:getExtendHeight()
	    local winSize = cc.Director:sharedDirector():getIFWinSize()
	    self:setContentSize(winSize)
	    self.m_flyNode:setVisible(false)

	    local tmpPoxY = 70
	    if (extH / 4 < tmpPoxY) then tmpPoxY = extH / 4 end
	    self.m_queueNode:setPositionY(self.m_queueNode:getPositionY() - tmpPoxY)

	    
		self.m_waitScroll = cc.ScrollView:create()

		local dx = 4
		local svipSwitch = CCCommonUtilsForLua:call("getPropById", "99001", "k1")
		if (CCCommonUtilsForLua:call("checkVersion", svipSwitch)) then
			self.ToolCreateWaitNodeCnt = tonumber(CCCommonUtilsForLua:call("getPropById", "7099", "queue_num")) + 5
			dx = 10
			self.m_waitScroll:setTouchEnabled(true)
		else
			self.ToolCreateWaitNodeCnt = 5
			dx = 4
			self.m_waitScroll:setTouchEnabled(false)
			self.m_SlideNode:setVisible(false)
		end

		local scrollSize = self.m_waitScrollNode:getContentSize()
		self.m_waitScroll:setViewSize(scrollSize)

		local contentSize = CCSizeMake(self.ToolCreateWaitNodeCnt * (ToolCreateWaitNodeSize + 10), scrollSize.height)
		self.m_waitScroll:setContentSize(contentSize)
		self.m_waitScroll:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.m_waitScroll:setDelegate()
		self.m_waitScroll:setTag(10)
		self.m_waitScrollNode:addChild(self.m_waitScroll)

		local function scrollViewDidScroll(view) self:scrollViewDidScroll(view) end
	    self.m_waitScroll:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

	    MyPrint("self.ToolCreateWaitNodeCnt", self.ToolCreateWaitNodeCnt)
		for i = 0, self.ToolCreateWaitNodeCnt - 1 do
			self.waitCell[i] = ToolCreateViewCell:create(i)
			self.waitCell[i].delegate = self
			self.waitCell[i]:setPosition(ccp((ToolCreateWaitNodeSize + dx) * i, 0))
			self.m_waitScroll:addChild(self.waitCell[i])

			self.waitCell[i]:setCancelBtnVisible(false)
			self.m_canUse[i] = true
		end

		for index = 1, 12 do
			self.m_toolNodeVec[index - 1] = self["m_tool" .. index .. "Node"]
		end
		
		self.m_curColor = 0 --WHiTE

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

		if (CCCommonUtilsForLua:isFunOpenByKey("Material_workshop")) then
			self.m_tipBtn:setVisible(true)
			self.m_changeSpr:setVisible(true)

			local uid = playerInfo:getProperty("uid")
			local colorkey = uid .. "_MateColor"
			local uColor = CCUserDefault:sharedUserDefault():getIntegerForKey(colorkey, 0)
			local max_crt_mate_color = ToolController:call("getInstance"):getProperty("MAX_CRT_MATE_COLOR")
			if (uColor > max_crt_mate_color) then uColor = max_crt_mate_color end
			self.m_curColor = uColor
		else
			self.m_tipBtn:setVisible(false)
			self.m_changeSpr:setVisible(false)
		end

		self:onUpdate()

		self.m_tipNode:setVisible(false)
		self.m_spdIcon:setVisible(false)

		self.m_sumGold = 99999
		self.m_oldSumTime = 1
		self.m_qid = QID_MAX
		self:onUpdateMainIcon()

		--设置空位
		local j = playerInfo:getProperty("materialBackup") - 2
		for i = self.ToolCreateWaitNodeCnt - 1, j + 1, -1 do
			if (i < 0) then break end

			if (self.waitCell[i]) then
				local lock_pic = CCLoadSprite:call("createSprite", "iron_lock.png")
				self.waitCell[i]:getWaitInNode():addChild(lock_pic)
				self.waitCell[i]:setCancelBtnVisible(false)
				self.m_canUse[i] = false
			end
		end

		self:onEnterFrame(0)
		self._openNum = 0
		self.m_curOptIdx = -1
		self.m_willIconPath = ""
		self.m_waitInterface = nil
		self.m_buyItemId = 0
		self.m_buyPrice = 0
		self.fromView = 0
		self.moreItemId = 0
		self.onExchangeMate = false
		self.m_bBtnagain = true
		self.m_fromEquipId = 0
		self._tmpGold = 0

		self.m_buyTouchNode:setVisible(false)
		self.m_tipBtn:setEnabled(true)

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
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

function ToolCreateView:showArcModel()
	self:call("setModelLayerOpacity",0)

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local scale = winSize.height / 960

	local spr = CCLoadSprite:call("createSprite", "arcdlg.png")
	spr:setAnchorPoint(ccp(0.5, 0.5))
	spr:setRotation(90)
	spr:setScale(6 * scale)
	spr:setPosition(ccp(winSize.width * 0.5, winSize.height * 0.5))
	self:addChild(spr)
end

function ToolCreateView.getView()
	if toolViewOpen then return toolView end
end

function ToolCreateView:onEnter()
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)

	local function callback1(pObj) self:updateCrtRet(pObj) end
	local function callback2(pObj) self:updateLockCell(pObj) end
	local function callback3(pObj) self:setViewByMate(pObj) end
	local function callback4(pObj) self:setViewByEquip(pObj) end
	local function callback5(pObj) self:accelerateCostGold(pObj) end
	local function callback6(pObj) self:doAutohavestMate(pObj) end
	local function callback7(pObj) self:onHaveTool(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	local handler4 = self:registerHandler(callback4)
	local handler5 = self:registerHandler(callback5)
	local handler6 = self:registerHandler(callback6)
	local handler7 = self:registerHandler(callback7)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "mateTool.create.end")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "updateLockCell")
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "setViewByMate")
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "setViewByEquip")
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, "accelerateCostGold")
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "havesttool")
	CCSafeNotificationCenter:registerScriptObserver(self, handler7, "msg_havetool")

	self._openNum = self._openNum + 1

	local animationManager = ccb["ToolCreateViewOwner"]["mAnimationManager"]
	animationManager:setAnimationCompletedCallback(function() self:AnimationFadeIn() end)
	animationManager:runAnimationsForSequenceNamed("FadeIn")

	local key = CCUserDefault:sharedUserDefault():getStringForKey("firstOpenToolCreateView", "")
	if (key == "") then
		CCUserDefault:sharedUserDefault():setStringForKey("firstOpenToolCreateView", "3120100")
		CCUserDefault:sharedUserDefault():flush()
    end

   	toolViewOpen = true
end

function ToolCreateView:onExit()
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	GlobalData:call("shared"):setProperty("isBind", false)
	if self.entry then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry) end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "mateTool.create.end")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "updateLockCell")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "setViewByMate")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "setViewByEquip")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "accelerateCostGold")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "havesttool")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_havetool")

	if (self.m_buyItemId ~= 0) then
		if (self.fromView == 1) then
			local dict1 = CCDictionary:create()
			dict1:setObject(CCString:create("EquipmentBagView"), "name")
			dict1:setObject(CCString:create("0"), "isFromWorkshop")
	 		LuaController:call("openPopViewInLua", dict1)

	 		local dict2 = CCDictionary:create()
			dict2:setObject(CCString:create("MateCreateView"), "name")
			dict2:setObject(CCString:create(tostring(self.m_buyItemId)), "itemId")
			dict2:setObject(CCString:create("0"), "type")
			dict2:setObject(CCString:create("0"), "count")
			dict2:setObject(CCString:create("0"), "nextCount")
	 		LuaController:call("openPopViewInLua", dict2)
		elseif (self.fromView == 2 and self.m_fromEquipId > 0) then
			local dict1 = CCDictionary:create()
			dict1:setObject(CCString:create("EquipmentCreateView"), "name")
			dict1:setObject(CCString:create(tostring(self.m_fromEquipId)), "itemId")
	 		LuaController:call("openPopViewInLua", dict1)
		end
	end

	toolViewOpen = false
end

function ToolCreateView:onCleanup()
	self = nil
end

function ToolCreateView:CellCancelBtnClick(cellIdx)
	MyPrint("ToolCreateView:CellCancelBtnClick", cellIdx)
	ToolController:call("cancelMakeTool", cellIdx + 1)
end

function ToolCreateView:onBoxBtnClick(pSender, event)
	if BeginnerStoryMgr:isInBeginnerStory() then 
		if not BeginnerStoryMgr:open_BuildingMenu("430000") then 
			return
		end
	end

	self:playClose()

	local dict1 = CCDictionary:create()
	dict1:setObject(CCString:create("EquipmentBagView"), "name")
	dict1:setObject(CCBool:create(true), "isFromWorkshop")
	LuaController:call("openPopViewInLua", dict1)
end

function ToolCreateView:onBuyBtnClick(pSender, event)
	local info = ToolController:call("getToolInfoByIdForLua", self.m_buyItemId)
	local price = self.m_buyPrice
	local cCount = 0
	local _type = info:getProperty("type")
	local para = info:call("getPara")
	if (_type == 3 and para ~= "") then cCount = tonumber(para) end

	local itemId = tostring(info:getProperty("itemId"))
	local url = CCCommonUtilsForLua:call("getIcon", itemId)
	local name = info:call("getName")
	local des = getLang(info:getProperty("des"))
	local color = info:getProperty("color")
	local handler = self:registerHandler(function(pObj) self:onBuy(pObj) end)
	local point = self.m_buyBg:convertToWorldSpace(ccp(0, 0))
	local dialog = StoreBuyConfirmDialog:call("showForLua2", url, name, des, price, color, handler, point, WorldResourceType.Gold, cCount)
	local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
	local maxNum = math.floor(gold / price)
	maxNum = math.max(1, maxNum)
	dialog:call("showSliderBar", maxNum)
end

function ToolCreateView:onBuy(pObj)
	local buyCount = 1
	if (pObj) then
		local cInt = tolua.cast(pObj, "CCInteger")
		if (cInt) then buyCount = cInt:getValue() end
	end

	local callfunc = cc.CallFunc:create(function() self:onRetBuy() end)
	ToolController:call("buyTool", self.m_buyItemId, buyCount, callfunc, 200 * buyCount, false, true, "StoreMall", true)
end

function ToolCreateView:onRetBuy()
	CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK)
end

function ToolCreateView:onOKCreateMate(index)
	index = index or -1

	if (self.m_qid == QID_MAX) then
		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_touchNode)
		local touchNodeSize = self.m_touchNode:getContentSize()
		self.m_waitInterface:setPosition(ccp(touchNodeSize.width / 2, touchNodeSize.height / 2))

		local itemId = self.m_makeTools[self.m_curOptIdx]
		ToolController:call("startMakeTool", itemId)
	else
		local tqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_MATE)
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		if (tqid ~= QID_MAX) then
			local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
			local qInfo = qInfos[tqid]
			if (qInfo:getProperty("allId") ~= "") then
				local s = qInfo:getProperty("allId")
				local vec = splitString(s, ";")
				local materialBackup = playerInfo:getProperty("materialBackup")
				local maxNoVipBackUp = materialBackup < 6 and materialBackup or 6
				local vipEndTime = playerInfo:getProperty("vipEndTime")
				local worldTime = GlobalData:call("getWorldTime")
				if ((#vec >= materialBackup) and (vipEndTime > worldTime) or (#vec >= maxNoVipBackUp and vipEndTime <= worldTime)) then
					if (playerInfo:getProperty("materialBackup") == 1) then
						CCCommonUtilsForLua:call("flyHint", "", "", getLang("111401"))
						return
					end

					--造材料顶替
					local vec_s = #vec - 2
					local itemId = self.m_makeTools[self.m_curOptIdx]
					for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
						if (index == i and index <= vec_s) then
							ToolController:call("startMakeTool", itemId, i + 1)
							break
						end
						if (i == self.ToolCreateWaitNodeCnt - 1) then
							self.moreItemId = itemId
							ToolController:call("cancelMakeTool", 1)
						end
					end
				else
					local vec_s = #vec - 2
					local itemId = self.m_makeTools[self.m_curOptIdx]
					for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
						if (index == i and index <= vec_s) then
							ToolController:call("startMakeTool", itemId, i + 1)
							break
						end
						if (i == self.ToolCreateWaitNodeCnt - 1) then
							ToolController:call("startMakeTool", itemId)
						end
					end
				end
			end
		end
	end
end

function ToolCreateView:onCostGoldBack()
	if (self.m_qid ~= QID_MAX) then
		if (self._tmpGold > 0) then
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			if (playerInfo:getProperty("gold") < self._tmpGold) then
				YesNoDialog:call("gotoPayTips")
				return
			end
		end

		QueueController:call("startCCDQueue", self.m_qid, "", false, self._tmpGold, "", 5)
		local curCDMateNum = EquipmentController:call("getInstance"):getProperty("m_curCDMateNum")
		EquipmentController:call("getInstance"):setProperty("m_curCDMateNum", curCDMateNum + 1)
	end
end

function ToolCreateView:setViewByMate(pObj)
	self.fromView = 1
	self.m_buyItemId = tolua.cast(pObj, "CCInteger"):getValue()
	self.m_boxBtn:setVisible(false)
	self.m_buyBtn:setVisible(false)
	self.m_buyPrice = 0

	local info = ToolController:call("getToolInfoByIdForLua", self.m_buyItemId)
	local iconPath = info:getProperty("icon") .. "png"
	local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", info:getProperty("color"))
	local nicon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
	CCCommonUtilsForLua:setSpriteMaxSize(nicon, 80, true)
	local nbg = CCLoadSprite:call("createSprite", bgPath)
	CCCommonUtilsForLua:setSpriteMaxSize(nbg, 80, true)
	self.m_buySprNode:addChild(nbg)
	self.m_buySprNode:addChild(nicon)
	self.m_buyPrice = info:getProperty("crt_gold")
	if (self.m_buyPrice) then self.m_price:setString(tostring(self.m_buyPrice)) end

	self.m_curColor = info:getProperty("color")

	local max_crt_mate_color = ToolController:call("getInstance"):getProperty("MAX_CRT_MATE_COLOR")
	if (self.m_curColor > max_crt_mate_color) then self.m_curColor = max_crt_mate_color end

	self:onUpdate()
end

function ToolCreateView:setViewByEquip(pObj)
	self.fromView = 2

	local dict = tolua.cast(pObj, "CCDictionary")
	self.m_buyItemId = tolua.cast(dict:objectForKey("itemId"), "CCInteger"):getValue()
	self.m_fromEquipId = tolua.cast(dict:objectForKey("equipId"), "CCInteger"):getValue()
	self.m_boxBtn:setVisible(false)
	self.m_buyBtn:setVisible(false)
	self.m_buyPrice = 0

	local info = ToolController:call("getToolInfoByIdForLua", self.m_buyItemId)
	local iconPath = info:getProperty("icon") .. ".png"
	local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", info:getProperty("color"))
	local nicon =  CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
	CCCommonUtilsForLua:setSpriteMaxSize(nicon, 80, true)
	local nbg = CCLoadSprite:call("createSprite", bgPath)
	CCCommonUtilsForLua:setSpriteMaxSize(nbg, 80, true)

	self.m_buySprNode:addChild(nbg)
	self.m_buySprNode:addChild(nicon)
	self.m_buyPrice = info:getProperty("crt_gold")

	local subT = CCCommonUtilsForLua:call("getEffectValueByNum", 248) * 60
	local lastTime = (info:getProperty("crt_cd") - subT) / (1 + CCCommonUtilsForLua:call("getEffectValueByNum", 204) / 100)
	if (lastTime > 0 and self.m_buyPrice > 0) then
		self.m_buyPrice = math.floor(self.m_buyPrice * (lastTime / info:getProperty("crt_cd")) + 0.5)
		self.m_buyPrice = math.max(1, self.m_buyPrice)
	else
		self.m_buyPrice = CCCommonUtilsForLua:call("getGoldByTime", lastTime)
	end

	if (self.m_buyPrice) then self.m_price:setString(tostring(self.m_buyPrice)) end

	self.m_curColor = info:getProperty("color")
	local max_crt_mate_color = ToolController:call("getInstance"):getProperty("MAX_CRT_MATE_COLOR")
	if (self.m_curColor > max_crt_mate_color) then self.m_curColor = max_crt_mate_color end

	self:onUpdate()
end

function ToolCreateView:updateCrtRet(pObj)
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	self.m_spdIcon:setVisible(false)
	self.m_lastTime:setString("")
	self.m_curIconNode:removeAllChildren()
	self:onUpdateMainIcon()
	self:onEnterFrame(0)

	if (self.moreItemId > 0) then
		ToolController:call("startMakeTool", self.moreItemId)
		self.moreItemId = 0
	end
end

function ToolCreateView:updateWaitCells(allId)
	if (allId ~= "") then
		--allId = ";;;;;"
		local vec = splitString(allId, ";")
		-- MyPrint("updateWaitCells allId", allId)
		-- for index, value in ipairs(vec) do
		-- 	MyPrint(index, value, type(value))
		-- end
		for i = 1, #vec - 1, 1 do
			if (self.waitCell[i - 1]) then
				MyPrint("updateWaitCells index", i - 1)
				self.waitCell[i - 1]:getWaitInNode():removeAllChildren()

				local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(vec[i + 1]))
				local bgName = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))
				local bg = CCLoadSprite:call("createSprite", bgName)
				CCCommonUtilsForLua:setSpriteMaxSize(bg, 120)
				self.waitCell[i - 1]:getWaitInNode():addChild(bg)

				local waitIconPath = CCCommonUtilsForLua:call("getIcon", vec[i + 1])
				local waitIcon = CCLoadSprite:call("createSprite", waitIconPath, CCLoadSpriteType_GOODS)
				CCCommonUtilsForLua:setSpriteMaxSize(waitIcon, 120)
				self.waitCell[i - 1]:getWaitInNode():addChild(waitIcon)
				self.waitCell[i - 1]:setCancelBtnVisible(true)
			end
		end

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local materialBackup = playerInfo:getProperty("materialBackup")
		local k = #vec - 2
		for j = materialBackup - 2, k + 1, -1 do
			if (j < 0) then break end
			if (self.waitCell[j]) then
				self.waitCell[j]:getWaitInNode():removeAllChildren()
				self.waitCell[j]:setCancelBtnVisible(false)
			end
		end
	end
end

function ToolCreateView:scrollViewDidScroll(view)
	if (view:getTag() == 10) then
		local offsetX = view:getContentOffset().x
		local sLength = self.ToolCreateWaitNodeCnt * (ToolCreateWaitNodeSize + 10)
		local nodeLength = self.m_waitScrollNode:getContentSize().width
		local minX = nodeLength - sLength
		local sPercent = (-1 * offsetX) / (-1 * minX)
		sPercent = sPercent < 1.0 and sPercent or 1.0
		sPercent = offsetX < 0 and sPercent or 0

		local barLength = self.m_SprSlideBar:getContentSize().width + 3
		local pX = (nodeLength - barLength) * sPercent + 3
		self.m_SprSlideBar:setPositionX(pX) 
	end
end

function ToolCreateView:onTouchBegan(x, y)
	if (self.m_tipNode:isVisible()) then return false end

	self.startPt = ccp(x, y)

	for i = 0, sizen(self.m_toolNodeVec) - 1, 1 do
		if (isTouchInside(self.m_toolNodeVec[i], x, y)) then
			self:refreshFlyNode(i)
			break
		end
	end

	if (isTouchInside(self.m_changeSpr, x, y)) then return false end

	self.m_makeNodeTouched = false
	if (isTouchInside(self.m_makeNode, x, y)) then self.m_makeNodeTouched = true end

	self.m_waitScrollNodeTouched = false
	if (isTouchInside(self.m_waitScrollNode, x, y)) then self.m_waitScrollNodeTouched = true end

	return true
end

function ToolCreateView:onTouchMoved(x, y)
	local curPt = ccp(x, y)
	local flyPos = self.m_flyNode:getParent():convertToNodeSpace(curPt)
	self.m_flyNode:setPosition(flyPos)

	if (self.m_flyNode:isVisible()) then
		if (isTouchInside(self.m_make2Node, x, y)) then
			self:onShowWillMate(true)
		elseif (isTouchInside(self.m_queueNode, x, y)) then
			for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
				if (isTouchInside(self.waitCell[i], x, y)) then
					self:onShowWillMate(true, i)
					break
				end

				if (i == self.ToolCreateWaitNodeCnt - 1) then
					self:onShowWillMate(false)
				end
			end
		else
			self:onShowWillMate(false)
		end
	end
end

function ToolCreateView:onTouchEnded(x, y)
	self.m_willIconPath = ""
	self.m_tipNode:setVisible(false)
	CCSafeNotificationCenter:call("postNotification", "msg_stop_build_shadow", CCString:create(tostring(self.m_buildId)))

	if (self.m_flyNode:isVisible()) then
		if (isTouchInside(self.m_queueNode, x, y)) then
			for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
				if (isTouchInside(self.waitCell[i], x, y)) then
					self:onOKCreateMate(i)
					break
				end
			end
		elseif (isTouchInside(self.m_make2Node, x, y)) then
			self:onOKCreateMate()
		end
		self.m_flyNode:setVisible(false)

		if (self.m_curOptIdx >= 0 and self.m_curOptIdx < sizen(self.m_toolNodeVec)) then
			self.m_toolNodeVec[self.m_curOptIdx]:setVisible(true)
		end
	else
		if ((self.m_makeNodeTouched and isTouchInside(self.m_makeNode, x, y)) or
			isTouchInside(self.m_touchNode, x, y)) then
			self.m_makeNodeTouched = false
			if (self.m_qid ~= QID_MAX and isTouchInside(self.m_makeNode, x, y)) then
				local maxCDMateNum = EquipmentController:call("getInstance"):getProperty("m_MaxCDMateNum")
				local curCDMateNum = EquipmentController:call("getInstance"):getProperty("m_curCDMateNum")
				local lastNum = maxCDMateNum - curCDMateNum
				if (lastNum > 0) then
					if CCCommonUtilsForLua:isFunOpenByKey("workshop_create_accelerate") then
						onFireEvent("open_ToolCreateAccelerateView")
					else
						local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_curCreatingItemId)
						local content = getLang("102532", tostring(lastNum))
						local yesfunc = cc.CallFunc:create(function() self:onCostGoldBack() end)
						local time = self.m_curTime
						local btnMsg = getLang("104903")
						local isBuild = false
						local sumTime = toolInfo:getProperty("crt_cd")
						local sumGold = self.m_sumGold
						local dialog = YesNoDialog:call("showTime", content, yesfunc, time, btnMsg, isBuild, sumTime, sumGold)
						if (CCCommonUtilsForLua:call("isTestPlatformAndServer", "material_speedup")) then
							dialog:call("showCdToolBtn", ItemSpdMenu.ItemSpdMenu_Mate, self.m_buildId, self.m_qid)
						end
					end
				else
					YesNoDialog:show(getLang("102533"))
				end
			end
		else
			if (isTouchInside(self.m_boxBtn, x, y) or (self.m_buyTouchNode:isVisible() and
				isTouchInside(self.m_buyTouchNode, x, y))) then
				return
			else
				for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
					if (isTouchInside(self.waitCell[i], x, y)) then
						local dis = ccpDistance(ccp(x, y), self.startPt)
						if (dis < 10) then
							local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
							if (self.m_canUse[i] == false) then
								self:openCell()
							elseif (i >= 5 and playerInfo:getProperty("vipEndTime") < GlobalData:call("getWorldTime")) then
								YesNoDialog:show(getLang("137604"))
							end
						end
						return
					end
				end
			end

			if (isTouchInside(self.m_waitScrollNode, x, y) or self.m_waitScrollNodeTouched) then
				self.m_waitScrollNodeTouched = false
				return
			end
			self:playClose()
		end
	end
end

function ToolCreateView:openCell()
	for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
		if (i < 5) then
			if (self.m_canUse[i] == false) then
				local tempId = 100101 + i
				local queue_unlock = CCCommonUtilsForLua:call("getPropById", tostring(tempId), "queue_unlock")
				self:showOpenCell(queue_unlock)
				return
			end
		else
			if (self.m_canUse[i] == false) then
				local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
				local sLevel = playerInfo:getProperty("SVIPLevel")
				if (sLevel == 0) then
					YesNoDialog:show(getLang("137603"))
					return
				else
					local sId = 7010 - 1 + sLevel
					local queue_num = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(sId), "queue_num"))
					if (queue_num == 0) then
						YesNoDialog:show(getLang("137603"))
						return
					else
						if (i > (5 - 1 + queue_num)) then
							YesNoDialog:show(getLang("137601"))
							return
						else
							local tempId = 100146 + i
							local queue_unlock = CCCommonUtilsForLua:call("getPropById", tostring(tempId), "queue_unlock")
							if (queue_unlock == "") then queue_unlock ="5|2000" end
							self:showOpenCell(queue_unlock)
							return
						end
					end
				end

				return
			end
		end
	end
end

function ToolCreateView:showOpenCell(queue_unlock)
	if (queue_unlock ~= "") then
		local vec = splitString(queue_unlock, "|")
		if (#vec == 2) then
			local _type = tonumber(vec[1])
			local cost = tonumber(vec[2])

			self.m_resType = type
			self.m_resCost = cost

			local yesfunc = cc.CallFunc:create(function() self:onCostResBack() end)

			if (cost > 0) then
				YesNoDialog:call("showResCost", getLang("135012"), yesfunc, getLang("102148"), false, cost, _type)
			else
				YesNoDialog:call("showResCost", getLang("135012"), yesfunc, getLang("103672"), false, cost, _type)
			end
		end
	end
end

function ToolCreateView:onCostResBack()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	if (self.m_resType == WorldResourceType.Wood) then
		if (resourceInfo:call("totalWood") < self.m_resCost) then
			CCCommonUtilsForLua:call("flyText", getLang("102197"))
		end
	elseif (self.m_resType == WorldResourceType.Iron) then
		if (resourceInfo:call("totalIron") < self.m_resCost) then
			CCCommonUtilsForLua:call("flyText", getLang("102197"))
		end
	elseif (self.m_resType == WorldResourceType.Food) then
		if (resourceInfo:call("totalFood") < self.m_resCost) then
			CCCommonUtilsForLua:call("flyText", getLang("102197"))
		end
	elseif (self.m_resType == WorldResourceType.Stone) then
		if (resourceInfo:call("totalStone") < self.m_resCost) then
			CCCommonUtilsForLua:call("flyText", getLang("102197"))
		end
	elseif (self.m_resType == WorldResourceType.Gold) then
		if (playerInfo:getProperty("gold") < self.m_resCost) then
			YesNoDialog:call("gotoPayTips")
		end
	end

	--开建造空位
	local curPlace = 0
	for i = 0, 4, 1 do
		if (self.m_canUse[i] == false) then
			curPlace = i + 2
			break
		end
	end

	ToolController:call("addMakeToolQueue", curPlace)
end

--开空位回调
function ToolCreateView:updateLockCell(p)
	local dict = tolua.cast(p, "CCDictionary")
	if (dict:valueForKey("materialBackup")) then
		local materialBackup = dict:valueForKey("materialBackup"):intValue()
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		playerInfo:setProperty("materialBackup", materialBackup)

		if (self.waitCell[materialBackup - 2]) then
			self.waitCell[materialBackup - 2]:getWaitInNode():removeAllChildren()
			self.waitCell[materialBackup - 2]:setCancelBtnVisible(false)
			self.m_canUse[materialBackup - 2] = true
		end
	end

	if (self.m_resCost > 0) then -- 同步资源
		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")

		if (dict:objectForKey("gold")) then
			local tmpInt = dict:objectForKey("gold"):intValue()
			UIComponent:call("updateGold", tmpInt)
		end

		if (dict:objectForKey("wood")) then
			local tmpInt = dict:objectForKey("wood"):intValue()
			resourceInfo:call("reduceWood", tmpInt)
		end

		if (dict:objectForKey("stone")) then
			local tmpInt = dict:objectForKey("stone"):intValue()
			resourceInfo:call("reduceStone", tmpInt)
		end

		if (dict:objectForKey("iron")) then
			local tmpInt = dict:objectForKey("iron"):intValue()
			resourceInfo:call("reduceIron", tmpInt)
		end

		if (dict:objectForKey("food")) then
			local tmpInt = dict:objectForKey("food"):intValue()
			resourceInfo:call("reduceFood", tmpInt)
		end

		CCSafeNotificationCenter:call("postNotification", MSG_CITY_RESOURCES_UPDATE)
	end
end

function ToolCreateView:refreshFlyNode(idx)
	if (idx >= sizen(self.m_makeTools) or idx >= sizen(self.m_toolNodeVec)) then return end

	local itemId = self.m_makeTools[idx]
	self.m_flyNode:removeAllChildren()
	self.m_flyNode:setVisible(true)
	self.m_curOptIdx = idx

	self.m_tipBg:setFlipX(false)
	if (idx == 0) then
		self.m_tipNode:setPosition(ccp(-30, 365))
	elseif (idx == 1) then
		self.m_tipNode:setPosition(ccp(-126, 308))
	elseif (idx == 2) then
		self.m_tipNode:setPosition(ccp(-170, 205))
	elseif (idx == 3) then
		self.m_tipNode:setPosition(ccp(-170, 93))
	elseif (idx == 4) then
		self.m_tipNode:setPosition(ccp(-124, -12))
	elseif (idx == 5) then
		self.m_tipNode:setPosition(ccp(-26, -73))
	elseif (idx == 6) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(30, 365))
	elseif (idx == 7) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(126, 308))
	elseif (idx == 8) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(170, 205))
	elseif (idx == 9) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(170, 93))
	elseif (idx == 10) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(124, -12))
	elseif (idx == 11) then
		self.m_tipBg:setFlipX(true)
		self.m_tipNode:setPosition(ccp(26, -73))
	end

	local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
	local toolId = tostring(itemId)
	local iconPath = CCCommonUtilsForLua:call("getIcon", toolId)
	self.m_willIconPath = iconPath

	local flyIcon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
	CCCommonUtilsForLua:setSpriteMaxSize(flyIcon, 160, true)
	self.m_flyNode:setPosition(self.m_toolNodeVec[idx]:getPosition())
	self.m_flyNode:addChild(flyIcon)

	self.m_toolNodeVec[idx]:setVisible(false)

	local subT = CCCommonUtilsForLua:call("getEffectValueByNum", 248) * 60
	local lastTime = (toolInfo:getProperty("crt_cd") - subT) / (1 + CCCommonUtilsForLua:call("getEffectValueByNum", 204) / 100)
	self.m_tipName:setString( CCCommonUtilsForLua:call("getNameById", toolId) )
	self.m_tipTime:setString( format_time(lastTime))

	self.m_tipNode:setVisible(true)
end

function ToolCreateView:onShowWillMate(show, exchange)
	exchange = exchange or -1
	MyPrint("QID WILLICONPATH", self.m_qid, self.m_willIconPath)
	if (self.m_qid == QID_MAX) then
		if (show and self.m_willIconPath ~= "") then
			if (self.m_curIconNode:getChildrenCount() <= 0) then
				CCSafeNotificationCenter:call("postNotification", "msg_play_build_shadow", CCString:create(tostring(self.m_buildId)))
			end
			self.m_curIconNode:removeAllChildren()

			local bgName = CCCommonUtilsForLua:call("getToolBgByColor", self.m_curColor)
			local bg = CCLoadSprite:call("createSprite", bgName)
			CCCommonUtilsForLua:setSpriteMaxSize(bg, 120, true)
			self.m_curIconNode:addChild(bg)

			local icon = CCLoadSprite:call("createSprite", self.m_willIconPath, CCLoadSpriteType_GOODS)
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 120)
			CCCommonUtilsForLua:setSpriteGray(icon, true)
			self.m_curIconNode:addChild(icon)
		else
			if (self.m_curIconNode:getChildrenCount() > 0) then
				CCSafeNotificationCenter:call("postNotification", "msg_stop_build_shadow", CCString:create(tostring(self.m_buildId)))
			end
			self.m_curIconNode:removeAllChildren()
		end
	elseif (self.m_willIconPath ~= "") then
		local _next = 0
		local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
		local qInfo = qInfos[self.m_qid]
		local vec = splitString(qInfo:getProperty("allId"), ";")
		_next = #vec - 1

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local materialBackup = playerInfo:getProperty("materialBackup")
		for i = 0, self.ToolCreateWaitNodeCnt - 1, 1 do
			local continue = false
			if (self.waitCell[i] and self.waitCell[i]:getCancelBtnVisible() or self.onExchangeMate) then
				if ( (exchange >= 0 and exchange <= i) or self.onExchangeMate) then
					if (exchange >= 0 and exchange <= #vec - 1) then --替换材料
						if (show) then
							for j = 1, #vec - 1, 1 do
								if (self.waitCell[j - 1]) then
									local itemId = vec[j + 1]
									local iconPath = CCCommonUtilsForLua:call("getIcon", itemId)
									local waitIcon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
									CCCommonUtilsForLua:setSpriteMaxSize(waitIcon, 120)

									local t = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
									local bgName = CCCommonUtilsForLua:call("getToolBgByColor", t:getProperty("color"))
									local bg = CCLoadSprite:call("createSprite", bgName)
									CCCommonUtilsForLua:setSpriteMaxSize(bg, 120)

									self.waitCell[j - 1]:getWaitInNode():removeAllChildren()
									self.waitCell[j - 1]:getWaitInNode():addChild(bg)
									self.waitCell[j - 1]:getWaitInNode():addChild(waitIcon)
									self.waitCell[j - 1]:setCancelBtnVisible(true)
								end
							end

							if (self.waitCell[exchange]) then
								self.waitCell[exchange]:getWaitInNode():removeAllChildren()
								self.waitCell[exchange]:setCancelBtnVisible(false)

								local icon = CCLoadSprite:call("createSprite", self.m_willIconPath, CCLoadSpriteType_GOODS)
								CCCommonUtilsForLua:setSpriteMaxSize(icon, 120)
								CCCommonUtilsForLua:setSpriteGray(icon, true)

								local bgName = CCCommonUtilsForLua:call("getToolBgByColor", self.m_curColor)
								local bg = CCLoadSprite:call("createSprite", bgName)
								CCCommonUtilsForLua:setSpriteMaxSize(bg, 120)

								self.waitCell[exchange]:getWaitInNode():addChild(bg)
								self.waitCell[exchange]:getWaitInNode():addChild(icon)

								self.onExchangeMate = true
								if (#vec < materialBackup and #vec - 1 ~= exchange) then
									if (self.waitCell[#vec - 1]) then
										self.waitCell[#vec - 1]:getWaitInNode():removeAllChildren()
									end
								end
							end
						end
					elseif (self.onExchangeMate) then
						self.onExchangeMate = false

						local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
						local qInfo = qInfos[self.m_qid]

						local vec = splitString(qInfo:getProperty("allId"), ";")
						for j = 1, #vec - 1, 1 do
							local itemId = vec[j + 1]
							local iconPath = CCCommonUtilsForLua:call("getIcon", itemId)
							local waitIcon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
							CCCommonUtilsForLua:setSpriteMaxSize(waitIcon, 120)

							local t = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
							local bgName = CCCommonUtilsForLua:call("getToolBgByColor", t:getProperty("color"))
							local bg = CCLoadSprite:call("createSprite", bgName)
							CCCommonUtilsForLua:setSpriteMaxSize(bg, 120)
							if (self.waitCell[j - 1]) then
								self.waitCell[j - 1]:getWaitInNode():removeAllChildren()
								self.waitCell[j - 1]:getWaitInNode():addChild(bg)
								self.waitCell[j - 1]:getWaitInNode():addChild(waitIcon)
								self.waitCell[j - 1]:setCancelBtnVisible(true)
							end
						end
					end

					return
				end
				continue = true
			end

			if (continue) then

			else
				_next = i
				break
			end
		end

		local i = materialBackup - 1
		if (_next >= i) then return end

		if (self.waitCell[_next]) then
			if (show) then
				local bgName = CCCommonUtilsForLua:call("getToolBgByColor", self.m_curColor)
				local bg = CCLoadSprite:call("createSprite", bgName)
				CCCommonUtilsForLua:setSpriteMaxSize(bg, 120)
				self.waitCell[_next]:getWaitInNode():addChild(bg)

				local icon = CCLoadSprite:call("createSprite", self.m_willIconPath, CCLoadSpriteType_GOODS)
				CCCommonUtilsForLua:setSpriteMaxSize(icon, 120)
				CCCommonUtilsForLua:setSpriteGray(icon, true)
				self.waitCell[_next]:getWaitInNode():addChild(icon)
			else
				self.waitCell[_next]:getWaitInNode():removeAllChildren()
			end
		end
	end
end

function ToolCreateView:flyEnd()
	self.m_flyNode:removeAllChildren()
	self.m_flyNode:setScale(1.0)
end

function ToolCreateView:onEnterFrame(dt)
	if (self.m_qid == QID_MAX) then return end

	local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
	local qInfo = qInfos[self.m_qid]

	local tmpCurTime = GlobalData:call("getWorldTime")
	if (qInfo:getProperty("startTime") == 0) then qInfo:setProperty("startTime", tmpCurTime) end

	local startTime = qInfo:getProperty("startTime")
	local finishTime = qInfo:getProperty("finishTime")

	self.m_sumTime = finishTime - startTime
	self.m_curTime = finishTime - tmpCurTime
	self.m_curTime = math.max(0, self.m_curTime)
	self.m_sumTime = math.max(1, self.m_sumTime)

	if (self.m_curTime > 0) then
		self.m_spdIcon:setVisible(true)
		if (finishTime <= 0) then
			self.m_curTime = 0
			self.m_sumTime = 1
		end
		self.m_lastTime:setString(format_time(self.m_curTime))
		self._tmpGold = self.m_sumGold * (self.m_curTime * 1.0 / self.m_oldSumTime) + 0.5
		self._tmpGold = math.max(1, self._tmpGold)
	else
		self:doAutohavestMate()
	end
end

function ToolCreateView:doAutohavestMate()
	QueueController:call("autoHavestMateTool", self.m_qid, self.m_buildId)
	self.m_spdIcon:setVisible(false)
	self.m_lastTime:setString("")
	self.m_curIconNode:removeAllChildren()
	self.m_qid = QID_MAX
end

function ToolCreateView:playClose()
	local animationManager = ccb["ToolCreateViewOwner"]["mAnimationManager"]
	animationManager:setAnimationCompletedCallback(function() self:AnimationClose() end)
	animationManager:runAnimationsForSequenceNamed("FadeOut")
end

function ToolCreateView:AnimationClose()
	self:call("closeSelf")
end

function ToolCreateView:AnimationFadeIn()
	local animationManager = ccb["ToolCreateViewOwner"]["mAnimationManager"]
	local name = animationManager:getLastCompletedSequenceName()
	if (name == "FadeIn") then self:AnimationLoop() end
end

function ToolCreateView:AnimationLoop()
	local m_loopL = CCLoadSprite:call("createSprite", "2-7.png")
	m_loopL:setPosition(ccp(-120, 100))
	self.m_loopNode:addChild(m_loopL)

	local m_loopR = CCLoadSprite:call("createSprite", "2-7.png")
	m_loopR:setPosition(ccp(120, 100))
	m_loopR:setFlipX(true)
	self.m_loopNode:addChild(m_loopR)

	local moveL = cc.MoveBy:create(0.4, ccp(20, -40))
	local delay1 = cc.DelayTime:create(0.4)
	m_loopL:runAction(cc.RepeatForever:create(cc.Sequence:create(moveL, moveL:reverse(), delay1)))

	local moveR = cc.MoveBy:create(0.4, ccp(-20, -40))
	local delay2 = cc.DelayTime:create(0.4)
	m_loopR:runAction(cc.RepeatForever:create(cc.Sequence:create(moveR, moveR:reverse(), delay2)))
end

function ToolCreateView:OnTipBtnClick(pSender, event)
	self.m_curColor = self.m_curColor + 1

	local max_crt_mate_color = ToolController:call("getInstance"):getProperty("MAX_CRT_MATE_COLOR")
	if (self.m_curColor > max_crt_mate_color) then self.m_curColor = 0 end --WHITE

	self:onUpdate()

	local colorName = CCCommonUtilsForLua:call("getColorName", self.m_curColor)
	--todo 
	FlyHint:call("createNoWait", "", "", getLang("111794", colorName), 3, 0)
	self.m_tipBtn:setEnabled(false)

	local node = cc.Node:create()
	self:addChild(node)
	performWithDelay(node, function() self:flagChange() end, 1.9)
end

function ToolCreateView:flagChange(_time)
	self.m_tipBtn:setEnabled(true)
end

function ToolCreateView:onUpdate()
	self.m_makeTools = {}

	local makeTools = ToolController:call("getInstance"):getProperty("m_makeTools")
	-- dump(makeTools, "makeTools")

	local count = 0
	for i = 1, #makeTools, 1 do
		local toolId = makeTools[i]
		local toolInfo = ToolController:call("getToolInfoByIdForLua", toolId)
		local color = toolInfo:getProperty("color")
		if (color == self.m_curColor) then 
			self.m_makeTools[count] = toolId 
			count = count + 1
		end
	end

	for i = 0, sizen(self.m_makeTools) - 1, 1 do
		if (i < sizen(self.m_toolNodeVec)) then
			self.m_toolNodeVec[i]:removeAllChildren()
			if (self.m_curColor ~= 0) then
				local bgName = "color_c_" .. tostring(self.m_curColor) .. ".png"
				local bg = CCLoadSprite:call("createSprite", bgName)
				bg:setPosition(ccp(58, 58))
				CCCommonUtilsForLua:setSpriteMaxSize(bg, 90, true)
				self.m_toolNodeVec[i]:addChild(bg)
			end

			local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self.m_makeTools[i]))
			local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
			icon:setPosition(ccp(58, 58))
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 90)
			self.m_toolNodeVec[i]:addChild(icon)
		end
	end

	if (self.m_curColor == 0) then --WHITE
		self.m_changeSpr:setColor(cc.c3b(255, 255, 255))
	elseif (self.m_curColor == 1) then --GREEN
		self.m_changeSpr:setColor(cc.c3b(138, 202, 115))
	elseif (self.m_curColor == 2) then --BLUE
		self.m_changeSpr:setColor(cc.c3b(99, 163, 228))
	elseif (self.m_curColor == 3) then --PURPLE
		self.m_changeSpr:setColor(cc.c3b(167, 136, 222))
	elseif (self.m_curColor == 4) then --ORANGE
		self.m_changeSpr:setColor(cc.c3b(255, 125, 83))
	elseif (self.m_curColor == 5) then --GOLDEN
		self.m_changeSpr:setColor(cc.c3b(255, 182, 45))
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local colorkey = playerInfo:getProperty("uid") .. "_MateColor"

	CCUserDefault:sharedUserDefault():setIntegerForKey(colorkey, self.m_curColor)
	CCUserDefault:sharedUserDefault():flush()
end

function ToolCreateView:onUpdateMainIcon()
	local tqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_MATE)
	if (tqid ~= QID_MAX) then
		local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
		local qInfo = qInfos[tqid]
		local key = qInfo:getProperty("key")
		local TmpItemId = QueueController:call("getItemId", key)

		self.m_curCreatingItemId = TmpItemId
		self.m_qid = tqid

		self.m_curIconNode:removeAllChildren()

		local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_curCreatingItemId)
		local color = toolInfo:getProperty("color")
		local bgName = CCCommonUtilsForLua:call("getToolBgByColor", color)
		local bg = CCLoadSprite:call("createSprite", bgName)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, 120, true)
		self.m_curIconNode:addChild(bg)

		local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self.m_curCreatingItemId))
		local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_GOODS)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 120)
		self.m_curIconNode:addChild(icon)

		local fadeTo1 = cc.FadeTo:create(0.5, 120)
		local fadeTo2 = cc.FadeTo:create(0.5, 255)
		local repeatForever = cc.RepeatForever:create(cc.Sequence:create(fadeTo1, fadeTo2))
		icon:runAction(repeatForever)

		self.m_sumGold = toolInfo:getProperty("crt_gold")
		self.m_oldSumTime = toolInfo:getProperty("crt_cd")
		self:updateWaitCells(qInfo:getProperty("allId"))
	end
end

function ToolCreateView:accelerateCostGold(pObj)
	local tbl = dictToLuaTable(pObj)
	self:onCostGoldBack()
end

function ToolCreateView:onHaveTool(pObj)
	local tbl = dictToLuaTable(pObj)
	local params = tbl.params
	if not params then return end
	if params.queue and table.isNilOrEmpty(params.queue.itemObj) then
		CCSafeNotificationCenter:postNotification("AccelerateViewClose")
	end
end
------------------------ToolCreateViewCell------------------------

function ToolCreateViewCell:create(idx)
	local node = ToolCreateViewCell.new()
	if (node:initNode(idx)) then
		return node 
	end
end

function ToolCreateViewCell:initNode(idx)
	self.m_idx = idx

	local proxy = cc.CCBProxy:create()
	local ccbUri = "ToolCreateViewCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local nodeSize = node:getContentSize()
	self:addChild(node)
	self:setContentSize(nodeSize)
	self.delegate = nil

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local vipEndTime = playerInfo:getProperty("vipEndTime")
	local worldTime = GlobalData:call("getWorldTime")

	if (self.m_idx >= 5 and vipEndTime < worldTime) then
		CCCommonUtilsForLua:setSpriteGray(self.m_sprBg, true)
	else
		CCCommonUtilsForLua:setSpriteGray(self.m_sprBg, false)
	end

	return true
end

function ToolCreateViewCell:onCancelBtnClick()
	if (self.delegate) then self.delegate:CellCancelBtnClick(self.m_idx) end
end

function ToolCreateViewCell:setCancelBtnVisible(visible)
	self.m_cancelBtn:setVisible(visible)
end

function ToolCreateViewCell:getCancelBtnVisible()
	return self.m_cancelBtn:isVisible()
end

function ToolCreateViewCell:getWaitInNode()
	return self.m_waitInNode
end

return ToolCreateView