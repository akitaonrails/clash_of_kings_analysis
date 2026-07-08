SuitStoneView = class("SuitStoneView", function() return cc.Node:create() end)
SuitStoneCell = class("SuitStoneCell", function (  )
	return cc.TableViewCell:create()
end)
SuitStoneCellCell = class("SuitStoneCellCell", function() return cc.Layer:create() end)

ccb.SuitStoneLuaView = ccb.SuitStoneLuaView or {}

function SuitStoneView.create( height )
	local ret = SuitStoneView.new(height)
	ret:initSelf()
	return ret
end

function SuitStoneView:ctor( height )
	local goldItemShowType = "58"
    local result = LiBaoController.getInstance():checkHasGoldItemByShowType(goldItemShowType)

    if result == true then
        height = height - 115
        local path = "game.LiBao.LuaGoldExchangeAdView"
        local advNode = Drequire(path).new(goldItemShowType, true)
        self:addChild(advNode, 10)
        advNode:setPosition(cc.p(320, height))
    end
	self:setContentSize(cc.size(640, height))
	self.data = {}
	self.itemId = 0
end

function SuitStoneView:initSelf( ... )
	
	CCLoadSprite:call("doResourceByCommonIndex", 8, true)
	CCLoadSprite:call("doResourceByCommonIndex", 11, true)
	CCLoadSprite:call("doResourceByCommonIndex", 100, true)
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 306, true)

	local size = self:getContentSize()

	local proxy = cc.CCBProxy:create()
	local ccbUri = "SuitStoneView"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	ccbNode:setPositionY(size.height)
	self:addChild(ccbNode)

	-- 多出来一些
	local totalh = size.height + 300
	local cury = 0
	while math.abs(cury) < totalh do
		local spr = CCLoadSprite:call("createSprite", "technology_09.png")
		spr:setAnchorPoint(cc.p(0.5, 1))
		spr:setPositionX(0)
		spr:setPositionY(cury)
		self.m_bgNode:addChild(spr)
		cury = cury - spr:getContentSize().height
	end

	cury = 0
	while math.abs(cury) < totalh do
		local spr = CCLoadSprite:call("createSprite", "The wall_01.png")
		spr:setAnchorPoint(cc.p(0.5, 1))
		spr:setPositionX(0)
		spr:setPositionY(cury)
		self.m_bottomBgNode:addChild(spr)
		cury = cury - spr:getContentSize().height
	end

	self.m_listNode = cc.Node:create()
	self.m_listNode:setContentSize(cc.size(640, size.height - 476.0))
	self.m_listNode:setAnchorPoint(cc.p(0, 0))
	self.m_listNode:setPosition(cc.p(0, 0))
	self:addChild(self.m_listNode)

	self:refreshData()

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

	self.m_tableView:reloadData()
	self.m_tableView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView:getContentSize().height))

	-- 119028=合成
	CCCommonUtilsForLua:call("setButtonTitle", self.m_composeBtn, getLang("119028"))

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
end

function SuitStoneView:refreshData(  )
	MyPrint("SuitStoneView:refreshData")
	self.data = {}
	local data = ToolController:call("getInstance"):getStoneData()
	--排序从小到大
	table.sort(data,function(a,b)
        local orderA =  tonumber(CCCommonUtilsForLua:getPropById(tostring(a), "order_num"))
		local orderB =  tonumber(CCCommonUtilsForLua:getPropById(tostring(b), "order_num"))
		return orderA < orderB
	end)
	dump(data, "stonedata")
	if nil == data then
		return
	end

	for i=1,#data do
		if i % 5 == 1 then
			self.data[#self.data + 1] = {}
		end
		local t = self.data[#self.data]
		t[#t + 1] = data[i]
	end 
	dump(self.data, "self.data")
end

function SuitStoneView:refreshTableView(  )
	self.m_tableView:reloadData()
	self.m_tableView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView:getContentSize().height))

end

function SuitStoneView:refreshTop(  )
	self.m_pBedgeNode:removeAllChildren()
	self.m_s1BedgeNode:removeAllChildren()
	self.m_s2BedgeNode:removeAllChildren()

	self.m_pTitleLabel:setString("")
	self.m_s1TitleLabel:setString("")
	self.m_s2TitleLabel:setString("")

	self.m_riskLabel1:setString("")
	self.m_riskLabel2:setString("")
	self.m_riskLabel3:setString("")
	self.m_riskName1:setString("")
	self.m_riskName2:setString("")
	self.m_composeBtn:setEnabled(false)

	local tinfo = ToolController:call("getToolInfoForLua", self.itemId)
	if nil == tinfo then
		return
	end

	local cnt = tinfo:call("getCNT")
	if cnt <= 0 then
		return
	end

	local nextId = ToolController:call("getInstance"):getStoneNext(self.itemId)
	local nextInfo = ToolController:call("getToolInfoForLua", nextId)
	if nil ~= nextInfo then
		local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(nextId)), CCLoadSpriteType.CCLoadSpriteType_GOODS)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 140, true)
		self.m_pBedgeNode:addChild(spr)

		local fd1 = cc.FadeTo:create(0.5, 0)
		local fd2 = cc.FadeTo:create(0.5, 180)
		local seq = cc.Sequence:create(fd1, fd2)
		spr:runAction(cc.RepeatForever:create(seq))
		local dialog = '190215'
		local tpe = CCCommonUtilsForLua:call("getPropByIdGroup", 'goods', tostring(nextId), "para5")
		if tpe == '1000' then
			-- 特殊改造 52376361=成功几率：{0}%
			dialog = '52376361'
		end
		self.m_riskLabel3:setString(getLang(dialog, CCCommonUtilsForLua:call("getPropById", tostring(nextId), "para4")))
		self.m_pTitleLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(nextId), "para")))
	end

	local spr1 = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(self.itemId)), CCLoadSpriteType.CCLoadSpriteType_GOODS)
	spr1:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_s1BedgeNode:addChild(spr1)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr1, 80, true)
	self.m_s1TitleLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para")))
	local tpe = CCCommonUtilsForLua:call("getPropByIdGroup", 'goods', tostring(self.itemId), "para5")
	local dialog = '190215'
	if tpe == '1000' then
		-- 特殊改造 52376361=成功几率：{0}%
		dialog = '52376361'
	end
	self.m_riskLabel1:setString(getLang(dialog, CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para4")))
	local ItemName = getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "name"))
	local nextId = ToolController:call("getInstance"):getStoneNext(self.itemId)
	local nextName = getLang(CCCommonUtilsForLua:call("getPropById", tostring(nextId), "name"))
	self.m_riskName1:setString(ItemName)
	self.m_kTitleLabel:setString(nextName)
	local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "color"))
	self.m_riskName1:setColor(CCCommonUtilsForLua:call("getItemColor", color))
	self.m_kTitleLabel:setColor(CCCommonUtilsForLua:call("getItemColor", color))
	local name = getLang(dialog, CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para4"))
	if cnt > 1 then
		local spr2 = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(self.itemId)), CCLoadSpriteType.CCLoadSpriteType_GOODS)
		spr2:setAnchorPoint(cc.p(0.5, 0.5))
		self.m_s2BedgeNode:addChild(spr2)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr2, 80, true)
		self.m_s2TitleLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para")))
		self.m_riskLabel2:setString(getLang(dialog, CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para4")))
		if nil ~= nextInfo then
			self.m_composeBtn:setEnabled(true)
		end
		self.m_riskName2:setString(ItemName)
		self.m_riskName2:setColor(CCCommonUtilsForLua:call("getItemColor", color))
	end
end

function SuitStoneView:scrollViewDidScroll( view )
	-- body
end

function SuitStoneView:cellSizeForTable( view, idx )
	return 640, 125
end

function SuitStoneView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = SuitStoneCell.create(self.data[idx], self.m_listNode)
    end
    return cell
end

function SuitStoneView:numberOfCellsInTableView( view )
	return #self.data
end

function SuitStoneView:onEnter(  )
	local function onGetMsgSuitStoneCellCellTouched( ref )
		MyPrint("onGetMsgSuitStoneCellCellTouched")
		self:onGetMsgSuitStoneCellCellTouched(ref)
	end
	local handler1 = self:registerHandler(onGetMsgSuitStoneCellCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_SuitStoneCellCell_touched")

	local function onGetMsgEndComposeStone( ref )
		MyPrint("onGetMsgEndComposeStone")
		-- self:refreshTop()
		local animationManager = ccb["SuitStoneLuaView"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("bown")
		self.m_pBedgeNode:stopAllActions()
		local delay = cc.DelayTime:create(0.6)
		local sct1 = cc.ScaleTo:create(0.5, 1.3, 1.3)
		local sct2 = cc.ScaleTo:create(0.5, 1, 1)
		local fun = function (  )
			self:refreshTop()
		end
		local call = cc.CallFunc:create(fun)
		self.m_pBedgeNode:runAction(cc.Sequence:create(delay, sct1, sct2, call))
	end
	local handler1 = self:registerHandler(onGetMsgEndComposeStone)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_end_compose_stone")
	self:refreshTop()
	self:refreshTableView(  )	
end

function SuitStoneView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_SuitStoneCellCell_touched")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_end_compose_stone")
end

function SuitStoneView:onGetMsgSuitStoneCellCellTouched( ref )
	if nil == ref then
		return
	end

	local itemId = ref:getValue()

	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end

	if tinfo:call("getCNT") == 0 then
		if itemId == self.itemId then
			self:refreshTop()
		end
		-- 190219=暂未拥有该升品石 -- 52802693=暂未拥有该海娄石
		local tipStr = GlobalDataCtr.checkIsGreenServer() and getLang("52802693") or getLang("190219")
		CCCommonUtilsForLua:call("flyHint", "", "", tipStr)
		return
	else
		self.itemId = itemId
		self:refreshTop()
	end
end

function SuitStoneView:onClickComposeBtn(  )
	require("game.CommonPopup.SelectLuaView")
	local function callback( num )
		MyPrint("callback", num)
		EquipmentController:call("getInstance"):startComposeStone(self.itemId, num)
		self.m_composeBtn:setEnabled(false)
	end
	local tinfo = ToolController:call("getToolInfoForLua", self.itemId)
	if nil == tinfo then
		return
	end

	local cnt = tinfo:call("getCNT")
	cnt = math.floor(cnt / 2)

	-- 167008=请选择合成数量
	local view = SelectLuaView.create(cnt, callback, getLang("167008"),{okBtnName=getLang("52237122"),showMaxBtn=true,maxBtnName=getLang("52237121"),maxCallBack=callback})
	PopupViewController:call("addPopupView", view)
end




function SuitStoneCell.create(data, touchnode)
	local ret = SuitStoneCell.new(data, touchnode)
	return ret
end

function SuitStoneCell:ctor( data, touchnode )
	self.touchnode = touchnode
	local proxy = cc.CCBProxy:create()
	local ccbUri = "SuitStoneCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

	self:setData(data)
end

function SuitStoneCell:setData( data )
	self.m_mainNode:removeAllChildren()

	if nil == data then
		return
	end
	
	for i=1,#data do
		local cell = SuitStoneCellCell.create(data[i], self.touchnode)
		cell:setPositionY(0)
		cell:setPositionX((i - 1) * 114)
		self.m_mainNode:addChild(cell)
	end
end






function SuitStoneCellCell.create( itemId, touchnode )
	local ret = SuitStoneCellCell.new(itemId, touchnode)
	return ret
end


function SuitStoneCellCell:ctor( itemId, touchnode )
	MyPrint("SuitStoneCellCell:ctor", itemId)
	self.itemId = itemId
	self.touchnode = touchnode
	local proxy = cc.CCBProxy:create()
	local ccbUri = "SuitStoneCellCell"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(ccbNode)

    local tinfo = ToolController:call("getToolInfoForLua", self.itemId)
    if nil == tinfo then
    	return
    end
    MyPrint("createIcon")
	self.m_iconNode:removeAllChildren()
	local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(self.itemId)), CCLoadSpriteType.CCLoadSpriteType_GOODS)
	spr:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
	self.m_iconNode:addChild(spr)
	self.m_spr = spr
	self.m_nameLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.itemId), "para")))

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)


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
    self.m_mainNode:setUseTouchScale(true)
	self.m_markSpr:setVisible(false)
	self:refreshSelf()
end

function SuitStoneCellCell:onGetCellTouched( ref )
	if nil == ref then
		return
	end
	local itemId = ref:getValue()
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end
	if tinfo:call("getCNT") <= 0 then
		return
	end
	if itemId == self.itemId then
		self.m_markSpr:setVisible(true)
	else
		self.m_markSpr:setVisible(false)
	end
end

function SuitStoneCellCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y) == false then
		return false
	end

	if isTouchInside(self.touchnode, x, y) == false then
		return false
	end

    self.m_mainNode:setTouchScaled(true)

	return true
end

function SuitStoneCellCell:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		dis = 20
	end

    self.m_mainNode:setTouchScaled(false)

	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end

	if isTouchInside(self.m_touchNode, x, y) == false then
		return
	end

	CCSafeNotificationCenter:call("postNotification", "msg_SuitStoneCellCell_touched", CCInteger:create(self.itemId))

end

function SuitStoneCellCell:onEnter(  )
	local function onGetMsgSuitStoneCellCellTouched( ref )
		MyPrint("onGetMsgSuitStoneCellCellTouched")
		self:onGetCellTouched(ref)
	end
	local handler1 = self:registerHandler(onGetMsgSuitStoneCellCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_SuitStoneCellCell_touched")

	local function onGetMsgEndComposeStone( ref )
		MyPrint("onGetMsgEndComposeStone")
		self:refreshSelf()
	end
	local handler2 = self:registerHandler(onGetMsgEndComposeStone)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_end_compose_stone")
end

function SuitStoneCellCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_SuitStoneCellCell_touched")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_end_compose_stone")
end

function SuitStoneCellCell:refreshSelf(  )
	local tinfo = ToolController:call("getToolInfoForLua", self.itemId)
	if nil == tinfo then
		return
	end

	local cnt = tinfo:call("getCNT")
	if cnt > 0 then
		CCCommonUtilsForLua:call("setSpriteGray", self.m_spr, false)
		self.m_nameLabel:setColor(cc.c3b(240, 162, 0))
	else
		CCCommonUtilsForLua:call("setSpriteGray", self.m_spr, true)
		self.m_nameLabel:setColor(cc.GRAY)
	end
	
	self.m_numLabel:setString(CC_CMDITOA(cnt))
end












