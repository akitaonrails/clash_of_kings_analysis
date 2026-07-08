--[[
	活跃奖励页签界面
--]]

local KingReturnActRewardView = class("KingReturnActRewardView", cc.Layer)

function KingReturnActRewardView:ctor ( )
	MyPrint('KingReturnActRewardView:ctor')
	self.ctl = ToNewServerController.getInstance()
	self.discountCtl = self.ctl.discountCtl
	-- ToNewServerController.getInstance():sendGetRewardDetail()
end

function KingReturnActRewardView:create(viewSize)
	local view = KingReturnActRewardView.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActRewardView_ui"):create(view, 0, viewSize)
	if view:initView() then
		return view
	end
end

function KingReturnActRewardView:initView( )
	self.ui.m_labelDesc:setString(getLang('4249621'))
	self.discountCtl:requestRewardState()
	self:showCallback()
	local label_wid = self.ui.m_dollorLabel:getContentSize().width
	self.ui.m_getMoreNode:setPositionX(self.ui.m_dollorLabel:getPositionX()+label_wid + 30)
	self:getXMLData()
	self:setViewData()
	self:setEnumView()

	if self.ctl.status ~= 1 then
		self.ui.m_picParentNode:setPositionY(self.ui.m_picParentNode:getPositionY() + 193)
		self.ui.m_enumNode:setVisible(false)
	end

	return true
end

function KingReturnActRewardView:showCallback()
    --从背包获取
	local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
	if tinfo then
		self.ownGold = tinfo:call("getCNT")
	else
		self.ownGold = 0
	end
	self.ui.m_dollorLabel:setString('$'..self.ownGold)
end

function KingReturnActRewardView:getXMLData( )
	self.xmlData = {}
	local XMLData = CCCommonUtilsForLua:getGroupByKey("lucky_return_exchange")
	-- dump(XMLData,"hxq XMLData is")
	dump(self.ctl.status,"hxq self.ctl.status is")
	
	self.enumData = {}
	
	local tMap = {}
	local rewardArray = {}
	for k,v in pairs(XMLData or {}) do
		local rwdId = v.reward
		--加载一下
		-- GlobalData:call("checkAndRequestRewardData", rwdId)
		table.insert(rewardArray, rwdId)
		local _itemId = k
		local _price = v.price
		local _picture = v.picture
		local _gold = v.gold --奖励金币数
		local _value = v.value --价值美元
		local _giftName = v.gift_name	
		if self.ctl.status == 5 then
			if v.is_new == "1" then
				self.xmlData[_itemId] = {parent = self, itemId = _itemId, rewardId = rwdId, giftName = _giftName, price = _price,picture = _picture,gold = _gold,value = _value, leftTime = 1}
			end
		elseif self.ctl.status == 1 then
			if v.is_new == "0" then
				self.xmlData[_itemId] = {parent = self, itemId = _itemId, rewardId = rwdId, giftName = _giftName,price = _price,picture = _picture,gold = _gold,value = _value, leftTime = 1}
			end
		else -- 活跃玩家
			if v.is_new == "1" then
				self.xmlData[_itemId] = {parent = self, itemId = _itemId, rewardId = rwdId, giftName = _giftName,price = _price,picture = _picture,gold = _gold,value = _value, leftTime = 1}
			end
		end
		--标记
		tMap[v.type] = 1	
	end
	--批量请求reward
	GlobalData:call("requestMultiRewardData", rewardArray)

	local function select(cell)
        if self.selectEnum == cell:getEnum() then
            return true
        else
            return false
        end
	end
	
	for k, _ in ipairs4ScatteredT(tMap) do 
		if not self.selectEnum then self.selectEnum = k end
		table.insert(self.enumData, { enum = k, selectCb = select }) 
	end
	local function sort(a, b) return a.enum < b.enum end
	table.sort(self.enumData, sort)
end

function KingReturnActRewardView:setViewData()
	self.tblData = {}

	local deleteFromTblData = self.discountCtl:getRewardData() or {}
	local leftTimesData = self.discountCtl:getRewardLeftTimesData() or {}
	for k, v in pairs(self.xmlData) do
		if leftTimesData[k] ~= nil then
			v.leftTime = leftTimesData[k]
		else
			v.leftTime = 1
		end
		if deleteFromTblData[k] ~= 1 and v.leftTime ~= 0 then
			self.tblData[#self.tblData+1] = v
		end
		
	end

	table.sort( self.tblData, function (a,b)
		return tonumber(a.price) < tonumber(b.price)
	end)
	local nums = 0
	for k, v in pairs(self.tblData or {}) do
		if tonumber(v.price ) <= self.ownGold then
			nums = nums + 1
		end
	end
	self.discountCtl.tipsNum = nums		
	CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")

	local showData = {}
	local fliter = (self.ctl.status == 1)
	for _, value in ipairs(self.tblData) do
		local _type = CCCommonUtilsForLua:call("getPropByIdGroup", "lucky_return_exchange", value.itemId, "type")
		if fliter then
			if _type == self.selectEnum then 
				table.insert(showData, value) 
			end
		else
			table.insert(showData, value) 
		end
	end

	if fliter then
		self.ui:setTableViewDataSource("m_listTableView", showData)
	else
		self.ui:setTableViewDataSource("m_listActView", showData)
	end
end

function KingReturnActRewardView:refreshView( )
	local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
	if tinfo then
		self.ownGold = tinfo:call("getCNT")
	else
		self.ownGold = 0
	end
	self.ui.m_dollorLabel:setString('$'..self.ownGold)
	local label_wid = self.ui.m_dollorLabel:getContentSize().width
	self.ui.m_getMoreNode:setPositionX(self.ui.m_dollorLabel:getPositionX()+label_wid + 30)
	self:setViewData()
end

function KingReturnActRewardView:onEnter( )
	local function fun(ref)
        self:refreshView()
    end
    local handler1 = self:registerHandler(fun)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'KingReturnActRewardView.refreshView')
end

function KingReturnActRewardView:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'KingReturnActRewardView.refreshView')
end

function KingReturnActRewardView:onClickGetMore()
	CCSafeNotificationCenter:postNotification("KingReturnView:getMoreMoney")
end

function KingReturnActRewardView:setEnumView()
	self.m_tableView = cc.TableView:create(self.ui.m_enumNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)                                                                                                                                                                                                                                                                                                                                                                                                   
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll1(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched1(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_enumNode:addChild(self.m_tableView)
	--self.m_tableView:setTouchEnabled(false)
	self.m_tableView:reloadData()
	self.originOffset = self.m_tableView:getContentOffset()
end

function KingReturnActRewardView:scrollViewDidScroll1(tabView)
	if tabView and self.originOffset then tabView:getContainer():setPosition(self.originOffset) end
end

function KingReturnActRewardView:cellSizeForTable1(tabView, idx)
    return 204, 193
end

function KingReturnActRewardView:tableCellAtIndex1(tabView, idx)
    if idx >= table.getn(self.enumData) then return end
    
    local cell = tabView:dequeueCell()
    if not cell then
        cell = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActEnumCell"):create()
    end
    cell:refreshCell(self.enumData[idx + 1], idx)
    return cell
end

function KingReturnActRewardView:tableCellTouched1(tab, cell)
	if cell then
		self.selectEnum = cell:getEnum()
		CCSafeNotificationCenter:postNotification("KingReturnActEnumCell:cellTouched")
		self:setViewData()
	end
end

function KingReturnActRewardView:numberOfCellsInTableView1(tabView)
    return #self.enumData
end

return KingReturnActRewardView