local MSG_REFREASH_TOOL_DATA = "msg_refreash_tool_data"
local FLOWER_LIMIT_UPDATE = "flower.limit.update"
local MSG_TOOL_CHANGE = "msg.tool.change"
local MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN = "buy.confirm.ok.without.tween"
local scheduler = CCDirector:sharedDirector():getScheduler()  
local GiveFlowerView = class("GiveFlowerView",
	function()
		return PopupBaseView:create() 
	end
)
GiveFlowerView.__index = GiveFlowerView

local FlowerToolCell = class("FlowerToolCell",
	function()
		return cc.Layer:create()
	end
)
FlowerToolCell.__index = FlowerToolCell

--------------------------------GiveFlowerView Start--------------------------------

function GiveFlowerView:ctor(  )
	-- body
	self.lastTime = 0
end

function GiveFlowerView:create(uid, name, abbr, pic, picVar, flowerVal, serverId)
	local view = GiveFlowerView.new()
	if (view:initView(uid, name, abbr, pic, picVar, flowerVal, serverId)) then
		return view
	end
end

function GiveFlowerView:initView(uid, name, abbr, pic, picVar, flowerVal, serverId)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)
		self.m_uid = uid
		self.m_name = name
		self.m_abbr = abbr
		self.m_pic = pic
		self.m_picVar = picVar
		self.m_flowerVal = flowerVal
		self.m_serverId = serverId
		self.m_curList = {}
		
		CCLoadSprite:call("doResourceByCommonIndex", 503, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "GiveFlowerView_lua.ccbi"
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
		self:setTitleName(getLang("164241"))
		
		local offY = 0
		if (not CCCommonUtilsForLua:isFunOpenByKey("throw_egg")) then
			offY = 90
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				offY = 220
			end
			self.m_otherNode:setVisible(false)
			self.m_topNode:setPositionY(self.m_topNode:getPositionY() + offY)
		end

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		CCCommonUtilsForLua:call("makeBatchBG", self.m_bgNode, winSize, ccp(0.5, 1), 1)

		local addHeight = self:call("getExtendHeight")
		self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - addHeight)

		local size = self.m_infoList:getContentSize()
		local listSize = CCSizeMake(size.width, size.height + addHeight + offY)
		self.m_infoList:setContentSize(listSize)

		self.m_tableView = cc.TableView:create(listSize)
		self.m_infoList:addChild(self.m_tableView)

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
		self.m_tableView:setPosition(ccp(5, 0))

		self.m_headImgNode = HFHeadImgNode:call("create")
		self.m_iconNode:removeAllChildren()
		if (self.m_pic ~= "") then
			self.m_pic = self.m_pic .. ".png"
			local head = CCLoadSprite:call("createSprite", self.m_pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
			CCCommonUtilsForLua:setSpriteMaxSize(head, 100)
			self.m_iconNode:addChild(head)
			if (CCCommonUtilsForLua:call("isUseCustomPic", self.m_picVar)) then
				local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", self.m_uid, self.m_picVar)
				self.m_headImgNode:call("initHeadImgUrl2", self.m_iconNode, picUrl, 1.0, 100, true)
			end
		end

		local alName = ""
		if (abbr ~= "") then alName = alName .. "(" .. abbr .. ")" end

		self.m_nameLabel:setString(alName .. self.m_name)
		self:updtateFlowerCountInfo()
	
		MyPrint("GiveFlowerView:initView")
		local cmd = myRequire("game.command.FlowerCanvassCdCommand").create(self.m_uid) 
		cmd:send()

		



		local x = self.m_flowerLabel:getPositionX() + self.m_flowerLabel:getContentSize().width * self.m_flowerLabel:getScaleX() + 50
		self.m_flowerIcon:setPositionX(x)




		
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn, getLang("9450289"))
		

		CCCommonUtilsForLua:setButtonTitle(self.m_recordBtn, getLang("164248"))	
		
		CCCommonUtilsForLua:setButtonTitle(self.m_flowerBtn, getLang("164249"))
		CCCommonUtilsForLua:setButtonTitle(self.m_eggBtn, getLang("164250"))

		self.m_info1Label:setString(getLang("164251"))
		local typeTools = ToolController:call("getInstance"):getProperty("m_typeTools")
		self.m_resList = typeTools[28]
		self.m_type = 1

		GeneralManager:call("getInstance"):call("getFlowerToolLimit", self.m_uid)

		self:updateInfo()

		return true
	end

	return false
end

function GiveFlowerView:retUpdateLimit( pobj )
	self.m_flowerVal = GeneralManager:call("getInstance"):getProperty("m_otherFlowerNum")
	self:updtateFlowerCountInfo()
	self:updateInfo()
end

function GiveFlowerView:updateInfo( )
	if (self.m_type == 1) then
		self.m_flowerBtn:setEnabled(false)
		self.m_eggBtn:setEnabled(true)
	else
		self.m_flowerBtn:setEnabled(true)
		self.m_eggBtn:setEnabled(false)
	end

	local t_cityLv = FunBuildController:call("getInstance"):call("getMainCityLv")
	self.m_curList = {}

	local count = #self.m_resList
	for i = 1, count, 1 do
		local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.m_resList[i])
		if (info:getProperty("type2") == self.m_type) then
			if (info:getProperty("price") > 0 and info:getProperty("limitLv") <= t_cityLv) then
				self.m_curList[#self.m_curList + 1] = info:getProperty("itemId")
			elseif (info:getProperty("price") <= 0 and info:call("getCNT") > 0) then
				self.m_curList[#self.m_curList + 1] = info:getProperty("itemId")
			end
		end
	end
	self.m_tableView:reloadData()
end

function GiveFlowerView:updtateFlowerCountInfo()
	self.m_flowerLabel:setString(getLang("164242", tostring(self.m_flowerVal)))
	local x = self.m_flowerLabel:getPositionX() + self.m_flowerLabel:getContentSize().width * self.m_flowerLabel:getScaleX() + 50
	self.m_flowerIcon:setPositionX(x)
end

function GiveFlowerView:refreshData( pobj )
	local flowerStr = tolua.cast(pobj, "CCString")
	if (flowerStr) then
		self.m_flowerVal = flowerStr:intValue()
		self:updtateFlowerCountInfo()
	end

	local t_cityLv = FunBuildController:call("getInstance"):call("getMainCityLv")
	self.m_curList = {}

	local count = #self.m_resList
	for i = 1, count, 1 do
		local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.m_resList[i])
		if (info:getProperty("type2") == self.m_type) then
			if (info:getProperty("price") > 0 and info:getProperty("limitLv") <= t_cityLv) then
				self.m_curList[#self.m_curList + 1] = info:getProperty("itemId")
			elseif (info:getProperty("price") <= 0 and info:call("getCNT") > 0) then
				self.m_curList[#self.m_curList + 1] = info:getProperty("itemId")
			end
		end
	end

	local offset = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	local miny = self.m_tableView:minContainerOffset().y
	local maxy = self.m_tableView:maxContainerOffset().y
	offset.y = math.max(miny, math.min(maxy, offset.y))
	self.m_tableView:setContentOffset(offset)

	self:updateUseInfo()
end


function GiveFlowerView:initCdTime(ref)
	MyPrint("GiveFlowerView:initCdTime ", ref)
	if ref == nil then 
		return
	end

	local srcCdTime = ref:valueForKey("srcCdTime"):doubleValue()
	local targetCdTime = ref:valueForKey("targetCdTime"):doubleValue()
	MyPrint("srcCdTime targetCdTime ", srcCdTime, targetCdTime)

	self.lastTime = math.max(srcCdTime, targetCdTime) 
	self:onEnterFrame(0)

	-- ref = dictToLuaTable(ref)
	-- if ref == nil then 
	-- 	return
	-- end
	-- local srcCdTime = tonumber(ref.srcCdTime)
	-- local targetCdTime = ref.targetCdTime
	-- if srcCdTime > targetCdTime then 
	-- 	self.lastTime = srcCdTime
	-- else
	-- 	self.lastTime = targetCdTime
	-- end
	-- self.lastTime = self.lastTime/1000


	-- if self.lastTime > 0
	-- 	CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn,format_time(self.lastTime))--显示倒计时
	-- 	self.m_lobbingBtn.setEnabled(false)
	-- else
	-- 	CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn, getLang("9450289"))--显示"拉票"
	-- 	self.m_lobbingBtn.setEnabled(true)
	-- end
	-- scheduler:scheduleScriptFunc(function()
	-- 	self.lastTime = self.lastTime-1
	-- end,1,false) 
end


function GiveFlowerView:onEnter()
	self:onEnterFrame(0)
	local function callback1(pObj) self:refreshData(pObj) end
	local function callback2(pObj) self:retUpdateLimit(pObj) end
	local function callback3(pObj) self:initCdTime(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_REFREASH_TOOL_DATA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, FLOWER_LIMIT_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "GET_FLOWER_CANVASS_CD_COMMAND")


	local function callback4(pObj) 
		local arr = CCArray:create()
		arr:addObject(CCString:create(self.m_uid))
		local playerInfo = GlobalData:call("getPlayerInfo")
		-- //  9450292=大家快来给{0}送鲜花吧！
		CCCommonUtilsForLua:call("shareInKindom", "9450292|" .. self.m_name, arr)
		if playerInfo:call("isInAlliance") then
			CCCommonUtilsForLua:call("shareInAlliance", "9450292|" .. self.m_name, arr)
		end
		self:initCdTime(pObj) 
	end
	local handler4 = self:registerHandler(callback4)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4,"GET_FLOWER_CANVASS_COMMAND")
	--self:setTitleName(getLang("164241"))
	UIComponent:call("getInstance"):call("showPopupView", 4)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end




function GiveFlowerView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, FLOWER_LIMIT_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_FLOWER_CANVASS_CD_COMMAND")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_FLOWER_CANVASS_COMMAND")
	self:getScheduler():unscheduleScriptEntry(self.entry)
	--self:getScheduler():unscheduleScriptEntry(self.entry1)
end

function GiveFlowerView:onCleanup()
	self = nil
end

function GiveFlowerView:onRecordBtnClick(pSender, event)
	local recordView = require("game.player.FlowerRecordView"):create(self.m_uid)
	PopupViewController:addPopupView(recordView)

end

function GiveFlowerView:onFlowerBtnClick(pSender, event)
	if (self.m_type == 1) then return end
	self.m_type = 1
	self:updateInfo()
	self:updateUseInfo()
end

function GiveFlowerView:onEggBtnClick(pSender, event)
	if (self.m_type == 2) then return end
	self.m_type = 2
	self:updateInfo()
	self:updateUseInfo()
end

function GiveFlowerView:onLobbingBtnClick(psender, event)
	MyPrint("GiveFlowerView:onLobbingBtnClick ")
	if CCCommonUtilsForLua:isFunOpenByKey("flower_vote") then 
		local cmd = require("game.command.FlowerCanvassCommand").create(self.m_uid)
		cmd:send()
		
		--local function updatefunc(dt) self:onEnterFrame(dt) end
		--self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
	else 
		LuaController:flyHint("", "", getLang("164560"))
	end
end

function GiveFlowerView:onEnterFrame(dt)
	if dt == nil then
		return 
	end
	MyPrint("GiveFlowerView:onEnterFrame")
	local now = GlobalData:call("getTimeStamp")
	self.cdTime = (self.lastTime/1000) - now
	MyPrint("self.cdTime >> ", self.cdTime)
	if self.cdTime > 0 then
		MyPrint("can't lobbing")
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn,format_time(self.cdTime))--显示倒计时
		self.m_lobbingBtn:setEnabled(false)
	else
		MyPrint("can lobbing")
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn, getLang("9450289"))--显示"拉票"
		self.m_lobbingBtn:setEnabled(true)
	end
end

function GiveFlowerView:updateUseInfo()
	self.m_info2Label:setString("")
	local maxSendFlower = GeneralManager:call("getInstance"):getProperty("m_maxSendFlower")
	local maxSendEgg = GeneralManager:call("getInstance"):getProperty("m_maxSendEgg")
	if (self.m_type == 1 and maxSendFlower > 0) then
		local __tmpStr = ""
		local curUseFlower = GeneralManager:call("getInstance"):getProperty("m_curUseFlower")
		local hasUse = maxSendFlower - curUseFlower
		__tmpStr = __tmpStr .. tostring(hasUse) .. "/" .. tostring(maxSendFlower)
		self.m_info2Label:setString(getLang("164302", __tmpStr))
	elseif (self.m_type == 2 and maxSendEgg > 0) then
		local __tmpStr = ""
		local curUseEgg = GeneralManager:call("getInstance"):getProperty("m_curUseEgg")
		local hasUse = maxSendEgg - curUseEgg
		__tmpStr = __tmpStr .. tostring(hasUse) .. "/" .. tostring(maxSendEgg)
		self.m_info2Label:setString(getLang("164304", __tmpStr))
	end
end

function GiveFlowerView:onHelpBtnClick(pSender, pCCControlEvent)
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45238")
end

function GiveFlowerView:cellSizeForTable(table, idx)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return 1476, 290
	end
	return 610, 145
end

function GiveFlowerView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_curList) then return end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		node:setData(self.m_type, self.m_curList[idx + 1])
	else
		local node = FlowerToolCell:create(self.m_type, self.m_curList[idx + 1], self.m_infoList, self.m_uid, self.m_serverId)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function GiveFlowerView:numberOfCellsInTableView(table)
	return #self.m_curList
end

--------------------------------GiveFlowerView End--------------------------------



--------------------------------FlowerToolCell Start--------------------------------
function FlowerToolCell:create(resType, itemId, touchNode, uid, serverId)
	local node = FlowerToolCell.new()
	if (node:initNode(resType, itemId, touchNode, uid, serverId)) then
		return node
	end
end

function FlowerToolCell:initNode(resType, itemId, touchNode, uid, serverId)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "UseToolCell_lua.ccbi"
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

	self.m_uid = uid
	self.m_serverId = serverId
	self.m_touchNode = touchNode
	self.m_buyBtn:setSwallowsTouches(false)
	self.m_useBtn:setSwallowsTouches(false)
	self.m_waitInterface = nil
	self:setData(resType, itemId)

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

function FlowerToolCell:setData(resType, itemId)
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	self.m_itemId = itemId
	self.m_resType = resType
	self.m_des2Label:setString("")

	local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", itemId)
	local name = toolInfo:call("getName")
	local des = toolInfo:getProperty("des")
	local num = toolInfo:call("getCNT")

	self.m_nameLabel:setString(name)
	self.m_desLabel:setString(getLang(des))
	self.m_numLabel:setString(tostring(num))

	self.m_price = toolInfo:getProperty("price")
	MyPrint("self.m_price", self.m_price)

	local itemId = toolInfo:getProperty("itemId")
	CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_picNode, CCSizeMake(90, 90))

	self.m_inBtnGoldNum:setString(CC_CMDITOA(self.m_price))
	CCCommonUtilsForLua:setButtonTitle(self.m_useBtn, getLang("102137"))
	self.m_btnMsgLabel:setString(getLang("104906"))

	if (num > 0) then
		self.m_buyNode:setVisible(false)
		self.m_buyBtn:setEnabled(false)
		self.m_useBtn:setVisible(true)
		self.m_useBtn:setEnabled(true)
	else
		self.m_buyNode:setVisible(true)
		self.m_buyBtn:setEnabled(true)
		self.m_useBtn:setVisible(false)
		self.m_useBtn:setEnabled(false)
	end
end

function FlowerToolCell:onFailSendFlowers(param)
	dump("FlowerToolCell:onFailSendFlowers+++")
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function FlowerToolCell:onEnter()
	local function callback1(pObj) self:refreshData(pObj) end
	local function callback2(pObj) self:addWaitInterface(pObj) end
	local function callback3(pObj) self:onSelNumCallBack(pObj) end
	local function callback4(pObj) self:onFailSendFlowers(pObj) end

	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	local handler3 = t:registerHandler(callback3)
	local handler4 = t:registerHandler(callback4)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_TOOL_CHANGE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "addWaitInterface")
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MAG_TOOLNUMSELVIEW_CALLBACK)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "fail_to_send_flowers")
end

function FlowerToolCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "addWaitInterface")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MAG_TOOLNUMSELVIEW_CALLBACK)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "fail_to_send_flowers")
end

function FlowerToolCell:onCleanup()
	--self = nil
end

function FlowerToolCell:onTouchBegan(x, y)
	if (isTouchInside(self.m_touchNode, x, y)) then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function FlowerToolCell:onTouchEnded(x, y)
	-- if (ccpDistance(self.m_touchPoint, ccp(x, y)) < 50) then
	-- 	if (self.m_buyBtn:isEnabled() and isTouchInside(self.m_buyBtn, x, y)) then
	-- 		self:onClickBuyBtn()
	-- 	elseif (self.m_useBtn:isEnabled() and isTouchInside(self.m_useBtn, x, y)) then
	-- 		self:onClickUseBtn()
	-- 	end
	-- end
end

function FlowerToolCell:refreshData(pObj)
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function FlowerToolCell:addWaitInterface(pObj)
	local touchSize = self.m_touchNode:getContentSize()
	self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_touchNode)
	self.m_waitInterface:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))
end

function FlowerToolCell:onClickUseBtn()
	MyPrint("FlowerToolCell:onClickUseBtn")
	if (not self:getParent()) then return end

	self:refreshData()

	local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.m_itemId)
	local cnt = toolInfo:call("getCNT")
	if (cnt == 1) then
		local use = GeneralManager:call("getInstance"):call("useFlowerTool", self.m_uid, tostring(self.m_serverId), tostring(self.m_itemId), 1, 0)
		if (use) then self:addWaitInterface() end
	else
     	local dict = CCDictionary:create()
		dict:setObject(CCString:create("ToolNumSelectView"), "name")
 		dict:setObject(CCString:create(tostring(self.m_itemId)), "itemId")
 		dict:setObject(CCString:create(tostring(23)), "opFrom")
 		dict:setObject(CCString:create(""), "targetId")
 		LuaController:call("openPopViewInLua", dict)
    end

    if (cnt <= 0) then
    	self.m_useBtn:setVisible(false)
    	self.m_useBtn:setEnabled(false)
    	if (toolInfo:getProperty("price") > 0) then
    		self.m_buyNode:setVisible(true)
    		self.m_buyBtn:setEnabled(true)
    	else
    		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
    	end
    end
end

function FlowerToolCell:onSelNumCallBack(pObj)
	local dict = tolua.cast(pObj, "CCDictionary")
	if (dict and dict:objectForKey("itemId") and dict:objectForKey("num")) then
		local itemId = dict:valueForKey("itemId"):intValue()
		if (itemId == self.m_itemId) then
			local num = dict:valueForKey("num"):intValue()
			local use = GeneralManager:call("getInstance"):call("useFlowerTool", self.m_uid, tostring(self.m_serverId),  tostring(self.m_itemId), num, 0)
			if (use) then self:addWaitInterface() end
		end
	end
end

function FlowerToolCell:onClickBuyBtn()
	MyPrint("FlowerToolCell:onClickBuyBtn")
	if (self.m_waitInterface ~= nil) then return end

	local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.m_itemId)
	local p = self.m_picNode:convertToWorldSpace(ccp(-55, -55))
	local url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
	local title = info:call("getName")
	local des = getLang(info:getProperty("des"))
	local price = info:getProperty("price")
	local color = info:getProperty("color")
	local function onYes(pObj) self:onYes(pObj)	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onYes)
	MyPrint("onYes handler", handler)
	local dialog = StoreBuyConfirmDialog:call("showForLua2", url, title, des, price, color, handler, p, WorldResourceType.Gold)
	if dialog then
		local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
		local maxNum = math.floor(gold / price)
		maxNum = math.max(1, maxNum)
		dialog:call("showSliderBar", maxNum)
	end
end

function FlowerToolCell:onYes(pObj)
	local num = 1
	if (pObj) then
		local cInt = tolua.cast(pObj, "CCInteger")
		if (cInt) then num = cInt:getValue() end
	end

	MyPrint("FlowerToolCell:onYes", num)

	CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)

	local use = GeneralManager:call("getInstance"):call("useFlowerTool",  self.m_uid, tostring(self.m_serverId), tostring(self.m_itemId), num, 1)
	if (use) then self:addWaitInterface() end
end

--------------------------------FlowerToolCell End--------------------------------

return GiveFlowerView
