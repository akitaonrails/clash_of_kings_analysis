local FLOWER_RECORD_UPDATE = "flower.record.update"

local FlowerRecordView = class("FlowerRecordView",
	function()
		return PopupBaseView:create() 
	end
)
FlowerRecordView.__index = FlowerRecordView

local FlowerRecordCell = class("FlowerRecordCell",
	function()
		return cc.Layer:create()
	end
)
FlowerRecordCell.__index = FlowerRecordCell
local btn_all,btn_sent,btn_recvd = 1,2,3
--------------------------------FlowerRecordView Start--------------------------------
function FlowerRecordView:create(uid)
	local node = FlowerRecordView.new()
	if (node:initNode(uid)) then
		return node
	end
end

function FlowerRecordView:initNode(uid)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)
		CCLoadSprite:call("doResourceByCommonIndex", 10, true)

		self.m_uid = uid

		local proxy = cc.CCBProxy:create()
		local ccbUri = "KingdomThroneHistoryView_lua.ccbi"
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
		self:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		local listSize = self.m_infoList:getContentSize()
		local newlistSize = CCSizeMake(listSize.width, listSize.height + 80)
		self.m_infoList:setContentSize(newlistSize)
		self.m_bg2:setContentSize(newlistSize)

		self.m_data = CCArray:create()
		self.m_data:retain()

		if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.0) end

		local viewSize = CCSizeMake(newlistSize.width, newlistSize.height - 20)
		self.m_tableView = cc.TableView:create(viewSize)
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
		self.m_tableView:setPosition(ccp(0, 5))

		CCCommonUtilsForLua:setButtonTitle(self.m_btnAll,getLang("9200279"))
		CCCommonUtilsForLua:setButtonTitle(self.m_btnSent,getLang("9200280"))
		CCCommonUtilsForLua:setButtonTitle(self.m_btnRecvd,getLang("9200281"))
		self:changeBtnStatus(btn_all)
		self.isFlowerCharmOpen = Drequire("game.player.FlowerDataController").isFlowerCharmOpen()
		self.m_btnAll:setVisible(self.isFlowerCharmOpen)
		self.m_btnSent:setVisible(self.isFlowerCharmOpen)
		self.m_btnRecvd:setVisible(self.isFlowerCharmOpen)

		self.m_titleLabel:setString(getLang("164257"))
		self.m_winIcon:setVisible(false)

		self.m_waitInterface = nil

		local flowerRecords = GeneralManager:call("getInstance"):getProperty("m_flowerRecords")
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local count = flowerRecords:count()
		local uid = playerInfo:getProperty("uid")
		if (count <= 0 or self.m_uid ~= uid) then
			self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_infoList)
			self.m_waitInterface:setPosition(ccp(newlistSize.width / 2, newlistSize.height / 2))
			GeneralManager:call("getInstance"):call("getFlowerRecord", self.m_uid)
		else
			self:refreshData()
		end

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

function FlowerRecordView:changeBtnStatus(btnIndex)
	self.curBtnIndex = btnIndex
	if btnIndex == btn_all then
		self.m_btnAll:setEnabled(false)
		self.m_btnSent:setEnabled(true)
		self.m_btnRecvd:setEnabled(true)
	elseif btnIndex == btn_sent then 
		self.m_btnAll:setEnabled(true)
		self.m_btnSent:setEnabled(false)
		self.m_btnRecvd:setEnabled(true)
	elseif btnIndex == btn_recvd then 
		self.m_btnAll:setEnabled(true)
		self.m_btnSent:setEnabled(true)
		self.m_btnRecvd:setEnabled(false)
	end
end

function FlowerRecordView:filterData()
	-- dump(self.curBtnIndex, "FlowerRecordView:filterData+++")
	if not self.allFlowerRecords then
		return CCArray:create()
	end
	if not self.isFlowerCharmOpen then 
		return self.allFlowerRecords
	end
	-- local arrayData1 = arrayToLuaTable(self.allFlowerRecords)
	-- dump(arrayData1, "all records data+++", 10)
	if self.curBtnIndex == btn_all then 
		return self.allFlowerRecords
	elseif self.curBtnIndex == btn_sent then 
		local arrayData = arrayToLuaTable(self.allFlowerRecords)
		-- dump(arrayData, "arrayData sent+++", 10)
		local newArrayData = {}
		if arrayData then 
			for k, v in pairs(arrayData) do
				if v and v.isSend == "1" then 
					newArrayData[#newArrayData+1] = v
				end
			end
			-- dump(newArrayData, "newArrayData+++")
			local retArray = CCArray:create()
			if #newArrayData > 0 then 
				retArray = luaToArray(newArrayData)
			end
			return retArray
		end
	elseif self.curBtnIndex == btn_recvd then 
		local arrayData = arrayToLuaTable(self.allFlowerRecords)
		-- dump(arrayData, "arrayData recvd+++", 10)
		local newArrayData = {}
		if arrayData then 
			for k, v in pairs(arrayData) do
				if v and v.isSend ~= "1" then 
					newArrayData[#newArrayData+1] = v
				end
			end
			-- dump(newArrayData, "newArrayData+++")
			local retArray = CCArray:create()
			if #newArrayData > 0 then 
				retArray = luaToArray(newArrayData)
			end
			return retArray
		end
	end
	return self.allFlowerRecords
end

function FlowerRecordView:reloadRecordsData(  )
	self.m_data:removeAllObjects()
	self.m_data:addObjectsFromArray(self:filterData())
	if self.m_data:count() >=1 then
		self.m_labelTips:setVisible(false)
	else
		self.m_labelTips:setVisible(true)
		self.m_labelTips:setString(getLang("161045"))
	end
	self.m_tableView:reloadData()
end

function FlowerRecordView:onBtnAllClick()
	self:changeBtnStatus(btn_all)
	self:reloadRecordsData()
end

function FlowerRecordView:onBtnSentClick()
	self:changeBtnStatus(btn_sent)
	self:reloadRecordsData()
end

function FlowerRecordView:onBtnRecvdClick()
	self:changeBtnStatus(btn_recvd)
	self:reloadRecordsData()
end

function FlowerRecordView:onEnter()
	local function callback1(pObj) self:retData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, FLOWER_RECORD_UPDATE)
end

function FlowerRecordView:onExit()
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, FLOWER_RECORD_UPDATE)
end

function FlowerRecordView:onCleanup()
	self.m_data:removeAllObjects()
	self.m_data:release()
	self = nil
end

function FlowerRecordView:onTouchBegan(x, y)
	return true
end

function FlowerRecordView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x ,y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FlowerRecordView:retData(param)
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self:refreshData()
end

function FlowerRecordView:refreshData()
	self.m_data:removeAllObjects()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local uid = playerInfo:getProperty("uid")
	if (self.m_uid == "0" or self.m_uid == uid) then
		self.allFlowerRecords = GeneralManager:call("getInstance"):getProperty("m_flowerRecords")
		self.m_data:addObjectsFromArray(self:filterData())
	else
		self.allFlowerRecords =  GeneralManager:call("getInstance"):getProperty("m_otherFlowerRecords")
		self.m_data:addObjectsFromArray(self:filterData())
	end

	if self.m_data:count() >=1 then
		self.m_labelTips:setVisible(false)
	else
		self.m_labelTips:setVisible(true)
		self.m_labelTips:setString(getLang("161045"))
	end

	self.m_tableView:reloadData()
end

function FlowerRecordView:cellSizeForTable(table, idx)
	if (idx >= self.m_data:count()) then
		return 0, 0
	end
	return 420, 100
end

function FlowerRecordView:tableCellAtIndex(table, idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = table:dequeueCell()

	if (cell == nil) then
		local node = FlowerRecordCell:create(self.m_infoList)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	local node = cell:getChildByTag(666)
	if (node) then
		-- local name = dict:valueForKey("name"):getCString()
		-- local itemId = dict:valueForKey("itemID"):intValue()
		-- local count = dict:valueForKey("count"):intValue()
		-- local time = dict:valueForKey("time"):intValue()
		-- local uid = dict:valueForKey("uid"):getCString()

		-- node:setData(name, time, itemId, count, uid)
		node:setData2(dict)
	end

	return cell
end

function FlowerRecordView:numberOfCellsInTableView(table)
	return self.m_data:count()
end
--------------------------------FlowerRecordView End--------------------------------



--------------------------------FlowerRecordCell Start--------------------------------
function FlowerRecordCell:create(touchNode)
	local node = FlowerRecordCell.new()
	if (node:initNode(touchNode)) then
		return node
	end
end

function FlowerRecordCell:initNode(touchNode)
	self.m_touchNode = touchNode

	local proxy = cc.CCBProxy:create()
	local ccbUri = "FlowerRecordCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	node:setPositionX(5)
	
	self:addChild(node)
	self:setContentSize(CCSizeMake(420, 100))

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

-- function FlowerRecordCell:setData(name, time, itemId, num, uid)
-- 	self.m_itemId = itemId
-- 	self.m_uid = uid
-- 	self.m_nameLabel:setString(name)

-- 	local numStr = "X"
-- 	self.m_numLabel:setString(numStr .. tostring(num))

-- 	self.m_iconNode:removeAllChildren()
-- 	CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.m_iconNode, CCSizeMake(45, 45))

-- 	self.m_time1Label:setString(CCCommonUtilsForLua:call("timeStampToYMD", time))
-- 	self.m_time2Label:setString(CCCommonUtilsForLua:call("timeStampToHour", time))
-- end

function FlowerRecordCell:setData2(dict)
	local name = dict:valueForKey("name"):getCString()
	local targetName = dict:valueForKey("targetName"):getCString()
	local itemId = dict:valueForKey("itemID"):intValue()
	local num = dict:valueForKey("count"):intValue()
	local time = dict:valueForKey("time"):intValue()
	local uid = dict:valueForKey("uid"):getCString()
	local isSend = dict:valueForKey("isSend"):intValue()

	self.m_itemId = itemId
	self.m_uid = uid

	local numStr = "X"
	self.m_numLabel:setString(numStr .. tostring(num))

	self.m_iconNode:removeAllChildren()
	CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.m_iconNode, CCSizeMake(45, 45))

	local FlowerDataController = Drequire("game.player.FlowerDataController")
	local isFlowerCharmOpen = FlowerDataController.isFlowerCharmOpen()
	self.m_pNodeCharmIns:setVisible(isFlowerCharmOpen)
	if not isFlowerCharmOpen then 
		self.m_nameLabel:setString(name)
		self.m_time1Label:setString(CCCommonUtilsForLua:call("timeStampToYMD", time))
		self.m_time2Label:setString(CCCommonUtilsForLua:call("timeStampToHour", time))
	else
		local dataTime = CCCommonUtilsForLua:call("timeStampToYMD", time).." "..CCCommonUtilsForLua:call("timeStampToHour", time)
		self.m_time1Label:setString(dataTime)
		self.m_pNodeCharmIns:setVisible(isSend == 1)
		if isSend == 1 then --isSend为1表示赠出
			local multi = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "para1") --每朵花实际代表的鲜花数量
			local charmValue = FlowerDataController.getPerFlowerCharm()*num*tonumber(multi)
			self.m_time2Label:setString(getLang("9200280"))
			self.m_pLabelCharmIns:setString(getLang("9200282", charmValue))
			self.m_nameLabel:setString(targetName)
		else
			self.m_nameLabel:setString(name)
			self.m_time2Label:setString(getLang("9200281"))
		end
	end
end

function FlowerRecordCell:onTouchBegan(x, y)
	if ((not isTouchInside(self.m_touchNode, x, y)) or (not isTouchInside(self, x, y))) then
		return false
	end
	self.m_touchPoint = ccp(x, y)
	return true
end

function FlowerRecordCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 20) then return end

	if (self.m_uid ~= "") then
		PopupViewController:call("removeAllPopupView")
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("RoleInfoView"), "name")
 		dict:setObject(CCString:create(self.m_uid), "uid")
 		LuaController:call("openPopViewInLua", dict)
 	end
end
--------------------------------FlowerRecordCell End--------------------------------

return FlowerRecordView