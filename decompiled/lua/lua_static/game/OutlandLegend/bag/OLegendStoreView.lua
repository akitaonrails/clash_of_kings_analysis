local bagTabStr = {
    "52902752", --52902752=装备
    "52902753", --52902753=情报
    "52902754", --52902754=材料
    "52902755", --52902755=奖励
}
local bagTabIconStr = {
    "ui_oLegend_icon_zhuangbei.png",
    "ui_oLegend_icon_qingbao_01.png",
    "ui_oLegend_icon_cailiao01.png",
    "ui_oLegend_icon_jiangli01.png",
}
local classOpenVec = {}
local bag_n_color = cc.c3b(150,137,109)
local bag_l_color = cc.c3b(251,235,187)
local BagTab_NUM = 4
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local StoreBagTabCell = class("StoreBagTabCell",function() return CCTableViewCell:new() end)
local StoreBagCell = class("StoreBagCell",function() return CCTableViewCell:new() end)

local OLegendStoreView = class("OLegendStoreView", PopupBaseView)
function OLegendStoreView:create(params)
	local view = OLegendStoreView.new()
    Drequire("game.OutlandLegend.bag.OLegendStoreView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendStoreView:initView()
	self.m_page = 1
    self.m_data = {}
	self.m_bagTabCellMap = {}
	local callback = function(idx)
        self:refreashTabList(idx)
    end
	for i = 1, BagTab_NUM, 1 do
		local  cell = StoreBagTabCell:create(i, self.m_page,callback);
		local x = 45 + (i-1) * 150
		cell:setPosition(x, 0);
		self.ui.m_tabList:addChild(cell);
		self.m_bagTabCellMap[i] = cell;
	end
	
	-- touch 事件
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

	self:initTableView()
	self:initEquipTableView()

	self.m_select = 0
	self.m_selectColIdx = -1
	local callback = function(idx, select)
		if self.m_select > 0 then
			--runTimeDelayFunc(self, function ()
				local cell = self.m_tableView:cellAtIndex(self.m_select-1)
				if cell then
					cell:hideDetail()
				end
			--end, 0.5)
		end
		self.m_select = idx
		local miny = self.m_tableView:minContainerOffset().y
		local pos = self.m_tableView:getContentOffset()
		self.m_tableView:reloadData()

		local mincurry = self.m_tableView:minContainerOffset().y
		pos.y = pos.y - miny + mincurry
		self.m_tableView:setContentOffset(pos)
		
		local cell = self.m_tableView:cellAtIndex(idx-1)
		if cell then
			self.m_selectColIdx = select
			cell:showDetail(select)
		end
	end
	self.m_callback = callback

	local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
    self.m_modelCtrl = FilterModelCtrl.new() 
	self:initSelectXmlData()

	self:refreshView()
	self.ui.m_filterLab:setString(getLang('115014'))
	return true
end

function OLegendStoreView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_rewardBtn, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function OLegendStoreView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_rewardBtn, x, y) then
		local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankReward"):create(self.m_myRank)
		PopupViewController:addPopupView(view)
    end
end

function OLegendStoreView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52902684"))
	self.ui.m_titleTxt:setString(getLang("52902684"))
	UIComponent:call("showPopupView", 1)

    registerScriptObserver(self, self.refreshView, "MSG_GET_BAG_DATA")
	gNotifierCenter:listen("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	gNotifierCenter:listen("outlandLegend_storeOpenEquip", self.onOpenEquip, self)
end

function OLegendStoreView:onExit()
    --gNotifierCenter:ignoreScope(self)
	unregisterScriptObserver(self, "MSG_GET_BAG_DATA")
	gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	gNotifierCenter:ignore("outlandLegend_storeOpenEquip", self.onOpenEquip, self)
end

function OLegendStoreView:onOpenEquip(data)
	if self.m_page ~= 1 then
		return 
	end
	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipPopup"):create(data)
	PopupViewController:addPopupView(view)
end

function OLegendStoreView:useToolRefresh(ref)
	LuaController:flyHint("","",getLang("9201316"))
	self:refreshView()
end

function OLegendStoreView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
end

function OLegendStoreView:onCloseClick(pSender, event)
	self:call("closeSelf")
end

function OLegendStoreView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function OLegendStoreView:refreshView()
	self.m_select = 0
	self.m_selectColIdx = -1
	self.m_allData = {}
	self.m_data = {}
	if not table.isNilOrEmpty(self.m_selectXmlData[self.m_page]) then
		self.m_modelCtrl.m_models = {}
		self.m_modelCtrl:initXmlModel(self.m_selectXmlData[self.m_page])
		local save_key = "OLegendStoreViewFilterNode_save_select"..self.m_page
		self.m_modelCtrl:loadSelect(save_key)

	end

	self:onSearch()

	self.ui.m_layerCenter:setVisible(self.m_page == 1)
	self.ui.m_listNode:setVisible(self.m_page ~= 1)
end

function OLegendStoreView:initSearch()
	self.ui.m_selectNode:removeAllChildren()
	local save_key = "OLegendStoreViewFilterNode_save_select"..self.m_page
    local node = Drequire("game.filter.OwnerFilterNode"):create()
    self.ui.m_selectNode:addChild(node)
    self.ui.m_selectNode:setVisible(true)
    node:setOnClickConfirmCallback(function()
        self.ui.m_selectNode:setVisible(false)
       -- self:refreshView()
	   self.m_modelCtrl:saveSelect(save_key)
	   self.m_select = 0
	   self.m_selectColIdx = -1
	   self:onSearch()
    end)
    node:setOnClickBgCallback(function()
        self:OnClickBgCbFilter()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function OLegendStoreView:OnClickBgCbFilter()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end

function OLegendStoreView:initSelectXmlData()
	self.m_selectXmlData = {}
	for i = 1, 4, 1 do
		table.insert(self.m_selectXmlData,{})
	end
	local data = luaXmlController:getGroupByKey("luaxml_outland_bag_select")
    for key, v in pairs(data) do
		local type = tonumber(v.type)
		table.insert(self.m_selectXmlData[type],v)
    end
end

function OLegendStoreView:onSearch()
	local data = OLegendItemController:getInstance():getItemModle():getItemDataByTab(self.m_page)
	local showData = data --all
	if not self.m_modelCtrl:isAll() then
		showData = self.m_modelCtrl:filter(data)
	end
	if self.m_page ~= 1 then
		self:searchData(showData)
		self.m_data = self.m_allData
		function sort(a,b)
			return atoi(a.order) > atoi(b.order)
		end
		table.sort(self.m_data, sort)
		self.m_tableView:reloadData()
	else
		self.m_allData = showData
		self.m_data = self.m_allData
		function sort(a,b)
			local aCfg = a.config
			local bCfg = b.config
			if atoi(aCfg.color) == atoi(bCfg.color) then
				if atoi(aCfg.type) == atoi(bCfg.type) then
					if atoi(aCfg.power_type) == atoi(bCfg.power_type) then
						return atoi(aCfg.power) > atoi(bCfg.power)
					else
						return atoi(aCfg.power_type) < atoi(bCfg.power_type)
					end
				else
					return atoi(aCfg.type) < atoi(bCfg.type)
				end
			else
				return atoi(aCfg.color) > atoi(bCfg.color)
			end
		end
		table.sort(self.m_data, sort)
		self:updateTableView()
	end
end

function OLegendStoreView:searchData(data)
	self.m_allData = {}
	classOpenVec = {}
	local closeFlag=0
	local itemId = ""
	local __num = 4
	local index = 0
	local count = 0
	for key, value in pairs(data) do
		count = count + #value
		--for k, v in pairs(value) do
			--local info = OLegendItemController:getInstance():getItemModle():getItemById(v.info.itemId)
			local tmpToolId = value.info.itemId		
			if index%__num==0 or index%__num==1 or index%__num==2 then
				itemId =  itemId..tmpToolId
				itemId =  itemId ..":"
			else
				itemId =  itemId .. tmpToolId
	
				table.insert(self.m_allData,tostring(itemId))
				itemId = ""
				classOpenVec[#classOpenVec + 1] = closeFlag
			end
			index = index + 1
		--end
		
	end
	if index % __num ~=0 then
		table.insert(self.m_allData,tostring(itemId))
		classOpenVec[#classOpenVec + 1] = closeFlag
	end
end

function OLegendStoreView:initEquipTableView()
    self.m_listTableView = CCTableView:create(cc.size(self.viewSize.width, self.viewSize.height ))
	self.m_listTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_listTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_listTableView:setDelegate()
    self.m_listTableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTableEquip(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_listTableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableViewEquip(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_listTableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndexEquip(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    self:setAnchorPoint(ccp(0, 0))
    self.ui.m_layerCenter:addChild(self.m_listTableView)
end

function OLegendStoreView:cellSizeForTableEquip(tab, idx)
	return 640, 172
end

function OLegendStoreView:numberOfCellsInTableViewEquip(tab)
    return #self.m_data
end

function OLegendStoreView:tableCellAtIndexEquip(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
	local v = self.m_data[idx + 1]
    local cell = tab:dequeueCell()
    if not cell then
		cell = Drequire("game.OutlandLegend.bag.OLegendStoreEquipCell"):create()
    end
    if cell then
		cell:refreshCell(v, idx)
	end
    return cell
end

function OLegendStoreView:updateTableView()
    -- self.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data) and self.m_page == 1)
	local offset = self.m_listTableView:getContentOffset()
    self.m_listTableView:reloadData()
	local contentSizeH = self.m_listTableView:getContentSize().height
	local y = self.viewSize.height - contentSizeH
	self.m_listTableView:setContentOffset(cc.p(0,y))
end

function OLegendStoreView:initTableView()
    self.ui.m_listNode:removeAllChildren()
	self.viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function OLegendStoreView:refreashTabList(selectedIdx)
	for i = 1, BagTab_NUM, 1 do
		self.m_bagTabCellMap[i]:refreshData(i, selectedIdx);
	end
	if self.m_page ~= selectedIdx then
		self.m_page = selectedIdx;
		self:refreshView()
	end
end

function OLegendStoreView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	if (idx + 1 == self.m_select) then
		local t = self.m_data[idx + 1]
		local num = #t
		return 640, 240	 + 124	
	else
		return 640, 124
	end
end

function OLegendStoreView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if cell == nil then
		
		cell = StoreBagCell:create()
	end
    if cell then
		cell:setData(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1,self.m_callback) 
		if idx + 1 == self.m_select then
			cell:showDetail(self.m_selectColIdx)
		end
	end
	return cell
end

function OLegendStoreView:numberOfCellsInTableView(table)
	local count = self.m_page == 1 and 1 or 4
	return math.ceil(#self.m_data)  or 0
end

function OLegendStoreView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function OLegendStoreView:onFilterClick()
	self:initSearch()
end

function StoreBagTabCell:create(index,  curSelectedIdx,callback)
    local cell = StoreBagTabCell.new()
	cell:initNode(index,  curSelectedIdx,callback)
    return cell	
end

function StoreBagTabCell:initNode( index,  curSelectedIdx,callback)
	local ccbUri = "StoreBagTabCellNew.ccbi"
	local proxy = cc.CCBProxy:create()
	local node =  CCBReaderLoad(ccbUri, proxy, self)
	
	self:addChild(node)
	--self:setContentSize(node:getContentSize())
	self.m_callback = callback
    self:setData(index,curSelectedIdx);

    return true;
end

function StoreBagTabCell:setData( index, curSelectedIdx)

    self.m_index = index;
	self.m_curSelectedIdx = curSelectedIdx;
    local isSelected = index == self.m_curSelectedIdx;
	self.m_btnSelect:setVisible(isSelected);
    local frame = CCLoadSprite:call("loadResource", bagTabIconStr[index])
    if frame then
        self.m_tabIcon:setDisplayFrame(frame);
	end
	self.m_tabLabel:setString(getLang(bagTabStr[index]));
    if isSelected then
        self.m_tabLabel:setColor(bag_l_color);
	else
        self.m_tabLabel:setColor(bag_n_color);
	end
	self.m_btnTab:setTag(index);
	self:setTag(index);
	self.m_btnTab:setEnabled(not isSelected);
end

function StoreBagTabCell:refreshData( index, curSelectedIdx)
    self.m_curSelectedIdx = curSelectedIdx;
    local isSelected = index == self.m_curSelectedIdx;
    self.m_btnSelect:setVisible(isSelected);
    self.m_tabLabel:setString(getLang(bagTabStr[index]))
    if isSelected then
        self.m_tabLabel:setColor(bag_l_color);
    
    else
        self.m_tabLabel:setColor(bag_n_color);
	end
    self.m_btnTab:setEnabled(not isSelected);
end


function StoreBagTabCell:onClickBtn( pSender,  pCCControlEvent)
    if self.m_curSelectedIdx ~= self.m_index then
        self.m_curSelectedIdx = self.m_index;
		if self.m_callback then
			self.m_callback(self.m_index)
		end
	end
end

function StoreBagCell:create( )
    local view = StoreBagCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendStoreBagCell.ccbi",0,nil,true,{"onClickUseBtnClick"})
	if view:initView() then
		return  view
	end 
	
	return nil 
end

function StoreBagCell:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("102137"))--使用
	-- touch 事件
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
			return self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    self.ui.m_desLabel:setAnchorPoint(cc.p(0, 1))
    self.m_select = 0
    return true;
end

function StoreBagCell:setData( itemIds,type,idx,callback) 
	self.m_callback = callback
	self.m_select = 0
	self.m_idx = idx
	self.m_type = type
	local idArr = string.split(itemIds,":")
	self.m_idArr = idArr
	for i = 1, 4, 1 do
		self.ui["m_picNode"..i]:removeAllChildren()
		self.ui["m_numLabel"..i]:setString("")
	end
	for key, v in pairs(idArr) do
		local item = OLegendItemController:getInstance():getItemModle():getItemById(v)
		if item then
			local tbl = {itemId = v, type = 47, num = item.info.count}
            LibaoCommonFunc.createItemInfoShow(tbl, self.ui["m_picNode"..key], 100, nil, self.ui["m_numLabel"..key], nil, false)
		end
	end
	self:hideDetail()
end

function StoreBagCell:hideDetail()
	self.ui.m_desNode:setVisible(false)
	self.ui.m_itemsNode:setPositionY(0)
	self.ui.m_selectSpr:setVisible(false)
	self.ui.m_arrowSpr:setVisible(false)
end

function StoreBagCell:showDetail(selectIdx)
	self.m_select = selectIdx
	self.ui.m_desNode:setVisible(true)
	self.ui.m_itemsNode:setPositionY(240)
	self.ui.m_selectSpr:setVisible(true)
	self.ui.m_arrowSpr:setVisible(true)
	local item = OLegendItemController:getInstance():getItemModle():getItemConfig(self.m_idArr[selectIdx])
	local canUse = OLegendItemController:getInstance():checkItemCanUse(item)
	self.ui.m_useBtn:setEnabled(canUse)
	if item then
		self.ui.m_useBtn:setVisible(tonumber(item.type) ~= OLegendItemController.BagType.Material)
		self.ui.m_nameLabel:setString(getLang(item.name))
		self:setDesc(getLang(item.desc))
		if item.effect then
			local effectArr = string.split(item.effect,";")
			if #effectArr >= 2 then
				self.ui.m_effectLab:setString(getLang(effectArr[1],effectArr[2]))
			end
		end
		self.ui.m_effectLab:setVisible(not string.isNilOrEmpty(item.effect))
	end
	if self.ui["m_itemNode"..selectIdx] then
		local x = self.ui["m_itemNode"..selectIdx]:getPositionX()
		self.ui.m_selectSpr:setPositionX(x)
		self.ui.m_arrowSpr:setPositionX(x)
	end
end

function StoreBagCell:setDesc(text)
	local viewSize = self.ui.m_lbDesNode:getContentSize()
	local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
	local a = desLabel:getContentSize()
	local isOverlen = desLabel:getContentSize().height > viewSize.height
	self.ui.m_desLabel:setString(text)
	self.ui.m_desLabel:setVisible(not isOverlen)
    self.ui.m_lbDesNode:setVisible(isOverlen)
    if not isOverlen then
        return
    end
	self.ui.m_lbDesNode:removeAllChildren()
	local ContentLabel = desLabel
    desLabel:setAnchorPoint(cc.p(0, 0))
	desLabel:setColor(cc.c3b(182, 159, 119))
	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_lbDesNode:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_lbDesNode:addChild(scrollView)
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(desLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = desLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_lbDesNode:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function StoreBagCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function StoreBagCell:onTouchMoved(x, y)
end

function StoreBagCell:onTouchEnded(x, y)
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 10) then return end
	if isTouchInside(self.ui.m_pControlButton17, x, y) then
		self:onSelect(1)
	elseif isTouchInside(self.ui.m_pControlButton18, x, y) then
		self:onSelect(2)
	elseif isTouchInside(self.ui.m_pControlButton19, x, y) then
		self:onSelect(3)
	elseif isTouchInside(self.ui.m_pControlButton20, x, y) then
		self:onSelect(4)
	end
end

function StoreBagCell:onClickOpen(ration)
	if (CCCommonUtilsForLua:call("isFlip")) then
		ration = ration * (-1)
	end
	local rotateto = cc.RotateTo:create(0.2, ration)
	self.ui.m_arrowSpr:runAction(rotateto)
end

function StoreBagCell:onClickUseBtnClick(pSender, event)
	local id = self.m_idArr[self.m_select]
	local item = OLegendItemController:getInstance():getItemModle():getItemById(id)
	if item == nil then
		return
	end
	if tonumber(item.config.type) == OLegendItemController.BagType.Intelligence then
		local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(item.info.uuid,item.info.itemId,count)
		return
	end
	
	local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
	local useTitle = getLang("104955",getLang(item.config.name))
	local view = ToolNumSelectView:create(id, tonumber(item.info.count), nil, 16 , useTitle , "250058" , nil , nil ,nil,item.info.uuid)
	PopupViewController:addPopupView(view)
end

function StoreBagCell:onSelect(tag)
	if tag > #self.m_idArr or self.m_idArr[tag] == "" then
		return
	end
	if self.m_callback then
		self.m_callback(self.m_idx,tag)
	end
end

function StoreBagCell:useToolRefresh(ref)
	if self.m_select == 0 then
		return
	end
	if self.m_idArr[self.m_select] then
		local item = OLegendItemController:getInstance():getItemModle():getItemById(self.m_idArr[self.m_select])
		if item then
			local itemData = {itemId = self.m_idArr[self.m_select], type = 47, num = item.info.count}
            LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_picNode"..self.m_select], 100, nil, self.ui["m_numLabel"..self.m_select], nil, true)
		end
	end
end

function StoreBagCell:onEnter()
	gNotifierCenter:listen("USE_TOOL_CALLBACK", self.useToolRefresh, self)
end

function StoreBagCell:onExit( )
	gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.useToolRefresh, self)
end

return OLegendStoreView