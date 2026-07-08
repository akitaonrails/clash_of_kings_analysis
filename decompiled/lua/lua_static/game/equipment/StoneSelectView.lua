StoneSelectView = class("StoneSelectView", function (  )
	return PopupBaseView:call("create")
end)

StoneSelectCell = class("StoneSelectCell", function (  )
	return cc.TableViewCell:create()
end)

StoneSelectCellCell = class("StoneSelectCellCell", function (  )
	return cc.Layer:create()
end)

function StoneSelectView.create( groupId, posy , needNum, dataList)
	local ret = StoneSelectView.new(groupId, posy,needNum, dataList)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function StoneSelectView:ctor( groupId, posy , needNum, dataList)
	self.groupId = groupId
	self.data = {}
	self.m_posy = posy
	self.m_dataList = dataList
	self.m_needNum = 1
	if nil ~= needNum then
		self.m_needNum = needNum
	end
end

function StoneSelectView:initView( ... )
	MyPrint("StoneSelectView:initView", self.m_needNum)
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
	local ccbUri = "StoneSelectView"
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

function StoneSelectView:initData(  )
	MyPrint("StoneSelectView:initData")
	self.data = {}
	local info = EquipmentController:call("getBaseEquipmentInfoByGroupId", self.groupId)
	if nil == info then
		return
	end
	local level = info:call("getLevel")
	local data = self.m_dataList or ToolController:call("getInstance"):getFitStoneDataByEquipLevel(level)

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

function StoneSelectView:onEnter(  )
	local function onGetMsgStoneSelectCellCellTouched( ref )
		MyPrint("onGetMsgStoneSelectCellCellTouched")
		self:onGetMsgCellCellTouched(ref)
	end
	local handler1 = self:registerHandler(onGetMsgStoneSelectCellCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_StoneSelectCellCell_touched")
end

function StoneSelectView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_StoneSelectCellCell_touched")
end

function StoneSelectView:onGetMsgCellCellTouched( ref )
	if nil == ref then
		return
	end

	local preindex = 0
	for i=1,#self.data do
		if self.data[i].open then
			preindex = i
		end
	end


	local itemId = ref:getValue()
	local openIdx = 0
	for i=1,#self.data do
		local ids = self.data[i].ids
		for j=1,#ids do
			local id = ids[j]
			if id == itemId then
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

function StoneSelectView:refreshView(  )
	MyPrint("StoneSelectView:refreshView")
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

function StoneSelectView:onTouchBegan( x, y )
	if isTouchInside(self.m_listNode, x, y) then
		return false
	end
	return true
end

function StoneSelectView:onTouchEnded( x, y )
	if isTouchInside(self.m_listNode, x, y) then
		return
	end

	self:call("closeSelf")
end

function StoneSelectView:scrollViewDidScroll( view )
	
end

function StoneSelectView:cellSizeForTable( view, idx )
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

function StoneSelectView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = StoneSelectCell.create(self.data[idx], self.groupId, self, self.m_needNum)
    end
    return cell
end

function StoneSelectView:numberOfCellsInTableView( view )
	return #self.data
end








function StoneSelectCell.create( data, groupId, father ,needNum)
	local ret = StoneSelectCell.new(data, groupId, father, needNum)
	return ret
end

function StoneSelectCell:ctor( data, groupId, father , needNum)
	self.data = data
	self.groupId = groupId
	self.father = father
	self.needNum = 1
	if nil ~= needNum then
		self.needNum = needNum
	end
	local proxy = cc.CCBProxy:create()
	local ccbUri = "StoneSelectCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

    self.m_mergeBtn:setVisible(isFunOpenByKey("EquipmentAndObsidian_v2021"))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_mergeBtn, getLang("119028")) -- 119028=合成
	self:setData(data)
end

function StoneSelectCell:setData( data )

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

function StoneSelectCell:refreshMainNode(  )
	self.m_mainNode:removeAllChildren()

	for i=1,#self.data.ids do
		local cell = StoneSelectCellCell.create(self.data.ids[i])
		cell:setPositionY(0)
		cell:setPositionX((i - 1) * 125)
		cell:setBeActive(i == self.data.activeIdx and self.data.open)
		self.m_mainNode:addChild(cell)
	end
end

function StoneSelectCell:refreshDetailNode(  )
	MyPrint("StoneSelectCell:refreshDetailNode")
	self.m_arrowSpr:setPositionX(69.2 + (self.data.activeIdx - 1) * 125 )

	self.m_btn:setVisible(false)

	if self.data.activeIdx > #self.data.ids then
		return
	end
	dump(self.data, "self.data")
	local id = self.data.ids[self.data.activeIdx]
	MyPrint("id ", id)
	local name = CCCommonUtilsForLua:call("getPropById", tostring(id), "name")
	name = getLang(name)
	self.m_nameLabel:setString(name)
	-- 190215=升品几率：{0}%
	local percent = CCCommonUtilsForLua:call("getPropById", tostring(id), "para4")
	self.m_riskLabel:setString(getLang("190215", percent))

	local tpe = CCCommonUtilsForLua:call("getPropByIdGroup", 'goods', tostring(id), "para5")
	if tpe == '1000' then
		-- 特殊改造 52376361=成功几率：{0}%
		self.m_riskLabel:setString(getLang("52376361", percent))
	end

	local tinfo = ToolController:call("getToolInfoForLua", tonumber(id))
	if nil == tinfo then
		return
	end
	self.m_btn:setVisible(true)

	local totalcnt = tinfo:call("getCNT")
	local oncnt = EquipmentController:call("getInstance"):getPutOnStoneCntById(id)
	local left = totalcnt - oncnt


	local cache = EquipmentController:call("getInstance"):getCachedStonePutOnData()
	if cache[self.groupId] == id then
		-- 这个时候按钮是取回
		-- 190241=收回
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("190241"))
	elseif left > 0 then
		-- 可放置
		-- 111525=放置
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("111525"))
	else
		-- 却少 
		-- -- 190216=去合成
		-- CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("190216"))
		-- 164950=获取途径
		CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("164950"))
	end
	MyPrint("refreshDetailNode end")
end

function StoneSelectCell:onClickBtn(  )
	MyPrint("onClickBtn")
	local id = self.data.ids[self.data.activeIdx]
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(id))
	if nil == tinfo then
		return
	end
	local totalcnt = tinfo:call("getCNT")
	local oncnt = EquipmentController:call("getInstance"):getPutOnStoneCntById(id)
	local left = totalcnt - oncnt

	MyPrint("self.groupId", self.groupId)
	local tid = EquipmentController:call("getInstance"):getPutOnStoneByEquipGroupId( self.groupId )
	MyPrint("StoneSelectCell:onClickBtn left self.needNum", left, self.needNum)
	if tid == id then
		-- 这个时候按钮是取回
		EquipmentController:call("getInstance"):takeOffStone(self.groupId)
		CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")
		-- CCSafeNotificationCenter:postNotification("msg_suit_stone_take_off")
		self.father:call("closeSelf")
	elseif left >= self.needNum then
		-- 可放置
		-- 111525=放置
		EquipmentController:call("getInstance"):putOnStone(id, self.groupId,self.needNum)
		-- local dict = 
		CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_put_on",CCInteger:create(left))
		-- CCSafeNotificationCenter:postNotification("msg_suit_stone_put_on", CCInteger:create(left))
		self.father:call("closeSelf")
	else
		-- 缺少

		-- -- 190216=去合成
		-- PopupViewController:call("removeAllPopupView")
		-- local view = SuitListView:call("create")
		-- if nil ~= view then
		-- 	PopupViewController:call("addPopupInView", view)
		-- 	view:call("onClickStonBtn", nil, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
		-- end

		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(tonumber(id))
		PopupViewController:call("addPopupView", view)
	end
end

function StoneSelectCell:onClickMergeBtn()
    local itemId = self.data.ids[self.data.activeIdx]
    local view = Drequire("game.equipment.SuitStoneView_v2021"):create(itemId)
    PopupViewController:addPopupInView(view)
	self.father:call("closeSelf")
end






function StoneSelectCellCell.create( itemId)
	local ret = StoneSelectCellCell.new(itemId)
	return ret
end

function StoneSelectCellCell:ctor( itemId)
	MyPrint("StoneSelectCellCell:ctor", itemId)
	self.itemId = itemId

	local proxy = cc.CCBProxy:create()
	local ccbUri = "StoneSelectCellCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

	self.m_bgNode:removeAllChildren()
	self.m_iconNode:removeAllChildren()

	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end

	local color = tinfo:getProperty("color")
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

	local totalcnt = tinfo:call("getCNT")
	local oncnt = EquipmentController:call("getInstance"):getPutOnStoneCntById(itemId)
	MyPrint("StoneSelectCellCell:ctor itemId oncnt", itemId,oncnt)
	local left = totalcnt - oncnt

	left = math.max(0, left)
	self.m_numLabel:setString(CC_CMDITOA(left))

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
	MyPrint("StoneSelectCellCell ctor end")
end

function StoneSelectCellCell:onTouchBegan( x, y )
	MyPrint("StoneSelectCellCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end

	return false
end

function StoneSelectCellCell:onTouchEnded( x, y )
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

	CCSafeNotificationCenter:call("postNotification", "msg_StoneSelectCellCell_touched", CCInteger:create(self.itemId))
end

function StoneSelectCellCell:setBeActive( bact )
	self.m_markSpr:setVisible(bact)
end











