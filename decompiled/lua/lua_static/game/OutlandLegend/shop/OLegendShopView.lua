local fontColor_unselect = cc.c3b(166, 171, 176)
local fontColor_select = cc.c3b(251, 235, 187)
local OLegendShopCell = require("game.OutlandLegend.shop.OLegendShopCell")
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()

local OLegendShopView = class("OLegendShopView", PopupBaseView)
function OLegendShopView:create(params)
	local view = OLegendShopView.new()
    Drequire("game.OutlandLegend.shop.OLegendShopView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function OLegendShopView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_detail_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_detail_face2")
	CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Ghosts_face")
	
	self.m_baseData = params
	self.m_id = params.exchange
    self.m_data = {}
	self.m_switchNames = {}
	self.m_curTabIdx = 1 
	self.cellSelectedIdx = 0
	self.m_allData = {}

	local model = OLegendItemController:getInstance():getItemModle()
	self.model = model
	local exchange =  string.split(params.exchange,";")
	self.m_exchangeId = exchange
	for key, v in pairs(exchange) do
		local exchange_group = model:getExchangeGroupById(v)
		local name = getLang(exchange_group.shop_name) or ""
		table.insert(self.m_switchNames,name)
		table.insert(self.m_allData,{})
	end
	self:setSwitch()
	self.ui.m_tabLine:setVisible(#self.m_switchNames > 0)

	self.viewSize = self.ui.m_layerCenter:getContentSize()
	self:initTableView()

	registerNodeEventHandler(self)
	return true
end

function OLegendShopView:initTableView()
	self.ui.m_layerCenter:removeAllChildren()
    self.m_tableView = CCTableView:create(cc.size(self.viewSize.width, self.viewSize.height ))
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    self:setAnchorPoint(ccp(0, 0))
    self.ui.m_layerCenter:addChild(self.m_tableView)
end

function OLegendShopView:refreshView(tbl)
	local exchangeId = self.m_exchangeId[self.m_curTabIdx]
	local data = OLegendItemController:getInstance():getItemModle():getExchangeGroupById(exchangeId)
	self.isEquip = data.type == "2"
	self.m_data = self:getShopData(exchangeId, self.isEquip)
	self.ui.m_toolNode:removeAllChildren()
	local arr = string.split(data.currency,";")
	for key, v in pairs(arr) do
		self:createTool(v,key*30)
	end
	self.ui.m_toolNode:setPositionX(320 - (#arr * 40))
	
	local sf = CCLoadSprite:call("getSF", data.banner..".png")
	self.ui.m_bannerSpr:setSpriteFrame(sf)
	self.ui.m_shopNameLab:setString(getLang(data.shop_name))
	self.ui.m_desLab:setString(getLang(data.desc))

	self:updateTableView(self.cellSelectedIdx, tbl)
end

function OLegendShopView:getShopData(exchangeId, isEquip)
	self.m_data = self.m_allData[self.m_curTabIdx] or {}
	local data = {}
	for _, v in pairs(self.m_data) do
		v = self:getOneData(v, exchangeId, isEquip)
        table.insert(data, v)
	end
    return data
end

function OLegendShopView:getOneData(v, exchangeId, isEquip)
	v.exchangeId = exchangeId
	v.isEquip = isEquip
	local conditionArr = {}
	local unlockConditionData = {}
	local cfg = self.model:getExchangeById(v.configId)
	if cfg and cfg.unlock_condition then
		conditionArr = string.split(cfg.unlock_condition, ";" )
		for _, value in ipairs(v.unlockCondition or {}) do
			unlockConditionData[value.unlockId] = value.isFinished
		end
	end
	local conditionData = {}
	local conditionState = true
	for _, value in ipairs(conditionArr) do
		local okState = false
		local cfg = OL_MapController:getMapModule():getMapUnlockConfigById(value)
        if cfg.type == "1" then
            local itemId = cfg.key
            local curNum = OLegendItemController:getInstance():getItemModle():getItemCountById(cfg.key)
            okState = curNum<atoi(cfg.num)
			if curNum<atoi(cfg.num) then
				conditionState = false
			end
        elseif cfg.type == "2" or cfg.type == "3" then
			if unlockConditionData[value] ~= "1" then
				conditionState = false
			end
			okState = unlockConditionData[value] == "1"
        end
		table.insert(conditionData,{id=value,okState=okState})
	end
	v.conditionOkState = conditionState
	v.conditionData = conditionData

	local consumeData = {}
	if not string.isNilOrEmpty(v.consume) then
		consumeData = string.splitNSep(v.consume, "|;" )
	end
	v.consumeData = consumeData
	local consumeOkState = true
	for _, value in ipairs(consumeData) do
		local itemId = value[1]
		local curNum = self.model:getItemCountById(itemId)
		local targetNum = atoi(value[2])
		if curNum<targetNum then
			consumeOkState = false
			break
		end
	end
	v.consumeOkState = consumeOkState

	local itemId = v.target
	local tool = self.model:getItemById(itemId)
	local count = tool and tonumber(tool.info.count) or 0
    local reachMaxBuyNum = false
    local countStr = count
    if not string.isNilOrEmpty(v.maxOwned) and atoi(v.maxOwned)>0 then
        reachMaxBuyNum = count >= atoi(v.maxOwned)
	end
    v.reachMaxBuyNum = reachMaxBuyNum
    local reachLimitNum = false
    if not string.isNilOrEmpty(v.quota) and atoi(v.quota)>0 then
        reachLimitNum = count >= atoi(v.quota) 
	end
    v.reachLimitNum = reachLimitNum
	local canBuy = true
    if reachLimitNum or reachMaxBuyNum or not v.conditionOkState or not v.consumeOkState then
        canBuy = false 
    end
	v.canBuy = canBuy
	return v
end

function OLegendShopView:updateTableView(idx, tbl)
    self.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
	local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
	local contentSizeH = self.m_tableView:getContentSize().height
	local y = self.viewSize.height - contentSizeH
	if tbl then
		y = offset.y
	end
	self.m_tableView:setContentOffset(cc.p(0,y))
end

local conditionCellHeight = 50
function OLegendShopView:getCellHeight(data)
	local width, height = 640, 170
	local infoHeight = self.isEquip and 270 or 170
	local vHeight = infoHeight
	local titleHeight = 32
    if not table.isNilOrEmpty(data.conditionData) then
		vHeight = vHeight + #data.conditionData * conditionCellHeight + titleHeight
    end
    if not table.isNilOrEmpty(data.consumeData) then
		vHeight = vHeight + #data.consumeData * conditionCellHeight + titleHeight
	end
	vHeight = vHeight + 20
	data.vHeight = vHeight
	return width,vHeight
end

function OLegendShopView:cellSizeForTable(tab, idx)
    local width, height = 640, 170
	if idx < #self.m_data then
		local data = self.m_data[idx+1]
		width, height = self:getCellHeight(data)
	end
	return width, height
end

function OLegendShopView:numberOfCellsInTableView(tab)
    return #self.m_data
end

function OLegendShopView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
	local v = self.m_data[idx + 1]
    local cell = tab:dequeueCell()
    if not cell then
		cell = Drequire("game.OutlandLegend.shop.OLegendShopCell"):create()
    end
    if cell then
		cell:refreshCell(v, idx)
	end
    return cell
end

function OLegendShopView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		local bg = {"Common666_butten_lanyeqian_zhong.png","Common666_butten_chengyeqian_xiao.png"}
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,56,bw},parKey="PveTaskView",fc_cfg = {fontColor_unselect,20},btn_bg = bg},handler(self,self.toggleIdx))
			
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
		self:setTouchGroupFontColor(1)
	end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function OLegendShopView:toggleIdx( switchIdx )
	self:setTouchGroupFontColor(switchIdx)
	if self.m_curTabIdx == switchIdx then
		return
	end
	self.m_curTabIdx = switchIdx
	self:refreshView()
end

function OLegendShopView:setTouchGroupFontColor( idx )
	if not self.m_touchGroup then
		return
	end
    for i,v in ipairs(self.m_touchGroup.m_btns) do
        local txt = v.m_btnTxt
        if txt then
            txt:setColor(idx == i and fontColor_select or fontColor_unselect)
        end
    end
end

function OLegendShopView:createTool(itemId,x)
	local model = OLegendItemController:getInstance():getItemModle()
	local config = model:getItemConfig(itemId)
	local count = model:getItemCountById(itemId)
	local scale = 0.3
	local bg = CCLoadSprite:createSprite(config.icon..".png")
	bg:setScale(scale)
	bg:setPosition(ccp(x, 0))
	self.ui.m_toolNode:addChild(bg)

	local lbl = cc.Label:create()
    lbl:setString('x '..count)
    lbl:setColor(cc.c3b(255,255,255))
    lbl:setSystemFontSize(18)
    lbl:setAnchorPoint(cc.p(0,0.5))
    lbl:setPosition(cc.p(x+bg:getContentSize().width/2*scale,-3))
    self.ui.m_toolNode:addChild(lbl)
end

function OLegendShopView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52902929"))
	self.ui.m_titleTxt:setString(getLang("52902929"))
	UIComponent:call("showPopupView", 1)

	gNotifierCenter:listen("MSG_GET_SHOP_DATA", self.onGetShopData, self)
	gNotifierCenter:listen("outlandLegend_ShopBuyItem", self.onBuyItem, self)
	gNotifierCenter:listen("OLEGEND_BUY_SUCCESS", self.refreshView, self)
	gNotifierCenter:listen("OLEGEND_UNLOCK_CONDITION_GO", self.onUnlockConditionGo, self)

	local cmd = OLegendItemController:getInstance():getItemCmd()
	cmd:reqMallData(self.m_baseData.point_Id)
end

function OLegendShopView:onExit()
	gNotifierCenter:ignore("MSG_GET_SHOP_DATA", self.onGetShopData, self)
	gNotifierCenter:ignore("outlandLegend_ShopBuyItem", self.onBuyItem, self)
	gNotifierCenter:ignore("OLEGEND_BUY_SUCCESS", self.refreshView, self)
	gNotifierCenter:ignore("OLEGEND_UNLOCK_CONDITION_GO", self.onUnlockConditionGo, self)
end

function OLegendShopView:onGetShopData(ref)
	self.m_allData = {}
	local data = ref.goodsArray
	for key, v in pairs(data) do
		local idx = 1
		for i = 1, #self.m_exchangeId, 1 do
			if self.m_exchangeId[i] == v.groupId then
				idx = i
				break
			end
		end
		if not self.m_allData[idx] then
			self.m_allData[idx] = {}
		end
		table.insert(self.m_allData[idx],v)
	end

	self:refreshView()
end

function OLegendShopView:onBuyItem(tbl)
	self.cellSelectedIdx = tbl.data.idx
	local data = tbl.data
	local buyNum = tbl.buyNum
	local cmd = OLegendItemController:getInstance():getItemCmd()
	cmd:reqMallBuy(data.groupId,data.configId,buyNum)
end

function OLegendShopView:onUnlockConditionGo(tbl)
	local cfg = tbl.cfg
	if not cfg then
		return
	end
	local unlockType = cfg.type
	if unlockType == "2" then
		gNotifierCenter:trigger("outlandLegend_select_map_point",cfg.unlock_method)
	elseif unlockType == "3" then
		OL_ChapterController:openChapterTaskViewById(cfg.key)
	end
	self:call("closeSelf")
	local curView = PopupViewController:call("getCurrentPopupView")
	if curView and curView.__cname == "OLegendBattleMainView" then
		PopupViewController:call('removePopupView', curView)
	end
end

function OLegendShopView:onCloseClick(pSender, event)
	self:call("closeSelf")
end

function OLegendShopView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

return OLegendShopView