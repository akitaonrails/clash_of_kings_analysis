SubEquipSelectView = class("SubEquipSelectView", function (  )
	return PopupBaseView:call("create")
end)

SubEquipSelectCell = class("SubEquipSelectCell", function (  )
	return cc.TableViewCell:create()
end)

SubEquipSelectCellCell = class("SubEquipSelectCellCell", function (  )
	return cc.Layer:create()
end)

function SubEquipSelectView.create( groupId, posy )
	local ret = SubEquipSelectView.new(groupId, posy)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function SubEquipSelectView:ctor( groupId, posy )
	self.groupId = groupId
	self.data = {}
	self.m_posy = posy
end

function SubEquipSelectView:initView( ... )
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local info = EquipmentController:call("getBaseEquipmentInfoByGroupId", self.groupId)
	if nil == info then
		return false
	end

	CCLoadSprite:call("doResourceByCommonIndex", 8, true)
	CCLoadSprite:call("doResourceByCommonIndex", 11, true)
	CCLoadSprite:call("doResourceByCommonIndex", 100, true)
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 306, true)

	local winsize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(winsize)
	local size = self:getContentSize()

	local proxy = cc.CCBProxy:create()
	local ccbUri = "SubEquipSelectView"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	ccbNode:setPositionY(self.m_posy)
	ccbNode:setPositionX(size.width * 0.5)
	self:addChild(ccbNode)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		ccbNode:setScale(2.4)
	end

	self:call("setModelLayerOpacity", 0)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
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
	self.touchLayer:setSwallowsTouches(true)

	self:initData()

	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	local function scrollViewDidScroll( view )
		return self:scrollViewDidScroll(view)
	end

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:setAnchorPoint(cc.p(0, 0))
	self.m_tableView:setPosition(cc.p(0, 0))
	self.m_tableView:reloadData()
	self.m_tableView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView:getContentSize().height))


	return true

end

function SubEquipSelectView:initData(  )
	MyPrint("SubEquipSelectView:initData")
	self.data = {}
	local info = EquipmentController:call("getBaseEquipmentInfoByGroupId", self.groupId)
	if nil == info then
		return
	end

	local data = {}
	local str = CCCommonUtilsForLua:call("getPropById", tostring(info:call("getEquipId")), "cotyledons")
	-- str = "10000414;10000424;10000434;10000444;10000454;10000404;1043514"
	if str ~= "" then
		str = string.split(str, ";")
		for i,v in ipairs(str) do
			local t = EquipmentController:call("getInstance"):getMyEquipsByEquipId(math.tonumber(v))
			if #t == 0 then
				data[#data + 1] = {type = 2, itemId = math.tonumber(v)}
			else
				for j,vv in ipairs(t) do
					data[#data + 1] = {type = 1, uuid = vv}
				end
			end
		end
	end

	for i=1,#data do
		if i % 5 == 1 then
			self.data[#self.data + 1] = {}
			if i == 1 then
				self.data[#self.data].open = true
			else
				self.data[#self.data].open = false
			end
			self.data[#self.data].activeIdx = 1
		end
		local t = self.data[#self.data]
		t.ids = t.ids or {}
		t.ids[#t.ids + 1] = data[i]
	end
	dump(self.data, "self.data")
end

function SubEquipSelectView:onEnter(  )
	-- local function onGetMsgSubEquipSelectCellCellTouched( ref )
	-- 	MyPrint("onGetMsgSubEquipSelectCellCellTouched")
	-- 	self:onGetMsgCellCellTouched(ref)
	-- end
	-- local handler1 = self:registerHandler(onGetMsgSubEquipSelectCellCellTouched)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_SubEquipSelectCellCell_touched")
end

function SubEquipSelectView:onExit(  )
	-- CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_SubEquipSelectCellCell_touched")
end

function SubEquipSelectView:cellCellTouched( data )
	if nil == data then
		return
	end

	local preindex = 0
	for i=1,#self.data do
		if self.data[i].open then
			preindex = i
		end
	end


	local openIdx = 0
	for i=1,#self.data do
		local ids = self.data[i].ids
		for j=1,#ids do
			if ids[j] == data then
				openIdx = i
				self.data[i].activeIdx = j
			end
		end
	end

	for i=1,#self.data do
		if i == openIdx then
			self.data[i].open = true
		else
			self.data[i].open = false
		end
	end

	if openIdx == #self.data and preindex ~= openIdx then
		self.m_tableView:reloadData()
		self.m_tableView:setContentOffset(cc.p(0, 0))
	else
		self:refreshView()
	end
end

function SubEquipSelectView:refreshView(  )
	MyPrint("SubEquipSelectView:refreshView")
	local off1 = self.m_tableView:getContentOffset()
	local size1 = self.m_tableView:getContentSize()
	self.m_tableView:reloadData()

	local size2 = self.m_tableView:getContentSize()
	self.m_tableView:setContentOffset(cc.p(0, off1.y - (size2.height - size1.height)))

	local viewsize = self.m_listNode:getContentSize()
	local maxoff = viewsize.height - size2.height
	if maxoff < 0 then
		maxoff = 0
	end
	local minoff = viewsize.height - size2.height
	local offnow = self.m_tableView:getContentOffset()
	if offnow.y < minoff then
		self.m_tableView:setContentOffset(cc.p(0, minoff))
	elseif offnow.y > maxoff then
		self.m_tableView:setContentOffset(cc.p(0, maxoff))
	end
end

function SubEquipSelectView:onTouchBegan( x, y )
	if isTouchInside(self.m_listNode, x, y) then
		return false
	end
	return true
end

function SubEquipSelectView:onTouchEnded( x, y )
	if isTouchInside(self.m_listNode, x, y) then
		return
	end

	self:call("closeSelf")
end

function SubEquipSelectView:scrollViewDidScroll( view )
	
end

function SubEquipSelectView:cellSizeForTable( view, idx )
	idx = idx + 1
	if idx > #self.data then
		return 0, 0
	end
	local data = self.data[idx]
	if data.open == true then
		return 640, 190
	end
	return 640, 108
end

function SubEquipSelectView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = SubEquipSelectCell.create(self.data[idx], self.groupId, self)
    end
    return cell
end

function SubEquipSelectView:numberOfCellsInTableView( view )
	return #self.data
end








function SubEquipSelectCell.create( data, groupId, father )
	local ret = SubEquipSelectCell.new(data, groupId, father)
	return ret
end

function SubEquipSelectCell:ctor( data, groupId, father )
	self.data = data
	self.groupId = groupId
	self.father = father
	local proxy = cc.CCBProxy:create()
	local ccbUri = "SubEquipSelectCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

	self:setData(data)
end

function SubEquipSelectCell:setData( data )

	self.data = data

	if data.open == true then
		self.m_mainNode:setPositionY(136)
		self.m_detailNode:setVisible(true)
	else
		self.m_mainNode:setPositionY(52)
		self.m_detailNode:setVisible(false)
	end

	self:refreshMainNode()
	self:refreshDetailNode()


end

function SubEquipSelectCell:refreshMainNode(  )
	self.m_mainNode:removeAllChildren()

	for i=1,#self.data.ids do
		local cell = SubEquipSelectCellCell.create(self.data.ids[i])
		cell:setPositionY(0)
		cell:setPositionX((i - 1) * 125)
		cell:setBeActive(i == self.data.activeIdx and self.data.open)
		cell.mview = self.father
		self.m_mainNode:addChild(cell)
	end
end

function SubEquipSelectCell:refreshDetailNode(  )
	MyPrint("SubEquipSelectCell:refreshDetailNode")
	self.m_arrowSpr:setPositionX(69.2 + (self.data.activeIdx - 1) * 125 )

	self.m_btn:setVisible(false)

	if self.data.activeIdx > #self.data.ids then
		return
	end
	dump(self.data, "self.data")
	-- local id = self.data.ids[self.data.activeIdx]
	local data = self.data.ids[self.data.activeIdx]
	local itemId = 0
	if data.type == 1 then
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", data.uuid)
		if nil == minfo then
			return
		end
		itemId = minfo:call("getEquipId")
	else
		itemId = data.itemId
	end

	MyPrint("itemId ", itemId)
	local name = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name")
	name = getLang(name)
	self.m_nameLabel:setString(name)
	self.m_btn:setVisible(true)
	self.m_btn:setEnabled(true)

	if data.type == 2 then
		-- 119006=锻造
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("119006"))
	elseif data.type == 1 then
		local uuid = data.uuid
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
		if nil == minfo then
			return
		end
		if minfo:call("getBeOn") then
			self.m_btn:setEnabled(false)
		elseif EquipmentController:call("getInstance"):isEquipAlreadyOn(uuid) then
			self.m_btn:setEnabled(false)
		else
		end
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("111525"))
	end




	-- 190215=升品几率：{0}%
	-- local percent = CCCommonUtilsForLua:call("getPropById", tostring(id), "para4")
	-- self.m_riskLabel:setString(getLang("190215", percent))

	-- local tinfo = ToolController:call("getToolInfoForLua", tonumber(id))
	-- if nil == tinfo then
	-- 	return
	-- end

	-- local totalcnt = tinfo:call("getCNT")
	-- local oncnt = EquipmentController:call("getInstance"):getPutOnStoneCntById(id)
	-- local left = totalcnt - oncnt


	-- local cache = EquipmentController:call("getInstance"):getCachedStonePutOnData()
	-- if cache[self.groupId] == id then
	-- 	-- 这个时候按钮是取回
	-- 	-- 190241=收回
	-- 	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("190241"))
	-- elseif left > 0 then
	-- 	-- 可放置
	-- 	-- 111525=放置
	-- 	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("111525"))
	-- else
	-- 	-- 却少 
	-- 	-- -- 190216=去合成
	-- 	-- CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("190216"))
	-- 	-- 164950=获取途径
	-- 	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("164950"))
	-- end
	-- MyPrint("refreshDetailNode end")
end

function SubEquipSelectCell:onClickBtn(  )
	MyPrint("onClickBtn")
	local data = self.data.ids[self.data.activeIdx]

	if data.type == 1 then
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", data.uuid)
		if nil == minfo then
			return
		end
		if minfo:call("getBeOn") then
			
		elseif EquipmentController:call("getInstance"):isEquipAlreadyOn(data.uuid) then
			-- 要去拿出
		else
			EquipmentController:call("getInstance"):putOnEquip(data.uuid, self.groupId)
			CCSafeNotificationCenter:call("postNotification", "msg_subequip_put_on")
			self.father:call("closeSelf")
		end
	else
		-- 去锻造
		local itemId = data.itemId
		local info = EquipmentController:call("getEquipInfoById", itemId)
		if nil ~= info then
			if info:call("isSuitEquip") then
				PopupViewController:call("removeAllPopupView")
				local suitId = info:call("getSuitId")
				local sinfo = EquipmentController:call("getSuitInfoById", suitId)
				if sinfo then
					local groupId = sinfo:call("getSuitGroupId")
					local dict1 = CCDictionary:create()
					dict1:setObject(CCString:create("SuitDetailView"), "name")
					dict1:setObject(CCString:create(tostring(groupId)), "suitGroupId")
			 		LuaController:call("openPopViewInLua", dict1)
			 	end
			else
				PopupViewController:call("removeAllPopupView")
				local dict1 = CCDictionary:create()
				dict1:setObject(CCString:create("EquipmentCreateView"), "name")
				dict1:setObject(CCString:create(tostring(itemId)), "itemId")
		 		LuaController:call("openPopViewInLua", dict1)
			end
		end
	end




	-- local tinfo = ToolController:call("getToolInfoForLua", tonumber(id))
	-- if nil == tinfo then
	-- 	return
	-- end
	-- local totalcnt = tinfo:call("getCNT")
	-- local oncnt = EquipmentController:call("getInstance"):getPutOnStoneCntById(id)
	-- local left = totalcnt - oncnt

	-- MyPrint("self.groupId", self.groupId)
	-- local tid = EquipmentController:call("getInstance"):getPutOnStoneByEquipGroupId( self.groupId )
	-- MyPrint("tid id", tid, id)
	-- if tid == id then
	-- 	-- 这个时候按钮是取回
	-- 	EquipmentController:call("getInstance"):takeOffStone(self.groupId)
	-- 	CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")
	-- 	self.father:call("closeSelf")
	-- elseif left > 0 then
	-- 	-- 可放置
	-- 	-- 111525=放置
	-- 	EquipmentController:call("getInstance"):putOnStone(id, self.groupId)
	-- 	CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_put_on")
	-- 	self.father:call("closeSelf")
	-- else
	-- 	-- 缺少

	-- 	-- -- 190216=去合成
	-- 	-- PopupViewController:call("removeAllPopupView")
	-- 	-- local view = SuitListView:call("create")
	-- 	-- if nil ~= view then
	-- 	-- 	PopupViewController:call("addPopupInView", view)
	-- 	-- 	view:call("onClickStonBtn", nil, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
	-- 	-- end

	-- 	require("game.CommonPopup.ItemGetMethodView")
	-- 	local view = ItemGetMethodView:create(tonumber(id))
	-- 	PopupViewController:call("addPopupView", view)
	-- end
end






function SubEquipSelectCellCell.create( data)
	local ret = SubEquipSelectCellCell.new(data)
	return ret
end

function SubEquipSelectCellCell:ctor( data)
	MyPrint("SubEquipSelectCellCell:ctor")
	-- self.itemId = itemId
	-- self.uuid = itemId
	self.data = data

	local proxy = cc.CCBProxy:create()
	local ccbUri = "SubEquipSelectCellCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

	self.m_yesSprite:setVisible(false)

	local itemId = 0
	if data.type == 1 then
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", data.uuid)
		if nil == minfo then
			return
		end
		itemId = minfo:call("getEquipId")
		if minfo:call("getBeOn") or EquipmentController:call("getInstance"):isEquipAlreadyOn(data.uuid) then
			self.m_yesSprite:setVisible(true)
		end
	else
		itemId = data.itemId
	end

	

	self.m_bgNode:removeAllChildren()
	self.m_iconNode:removeAllChildren()

	local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "color"))
	color = CCCommonUtilsForLua:call("getToolBgByColor", color)
	color = CCLoadSprite:call("createSprite", color)
	CCCommonUtilsForLua:call("setSpriteMaxSize", color, 90)
	color:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_bgNode:addChild(color)

	local icon = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
	icon = CCLoadSprite:call("createSprite", icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	icon:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90)
	self.m_iconNode:addChild(icon)

	if data.type == 2 then
		CCCommonUtilsForLua:call("setSpriteGray", icon, true)
		CCCommonUtilsForLua:call("setSpriteGray", color, true)
	end

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	MyPrint("SubEquipSelectCellCell ctor end")
end

function SubEquipSelectCellCell:onTouchBegan( x, y )
	MyPrint("SubEquipSelectCellCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end

	return false
end

function SubEquipSelectCellCell:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) == false then
		return
	end

	local dis = 10 
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		dis = 20 
	end

	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end

	self.mview:cellCellTouched(self.data)
	-- CCSafeNotificationCenter:call("postNotification", "msg_SubEquipSelectCellCell_touched", CCString:create(tostring(itemId)))
end

function SubEquipSelectCellCell:setBeActive( bact )
	self.m_markSpr:setVisible(bact)
end











