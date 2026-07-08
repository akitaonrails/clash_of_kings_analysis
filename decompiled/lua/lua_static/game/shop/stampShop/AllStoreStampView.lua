-- 印记商店
local AllStoreStampView = class("AllStoreStampView",
    function()
        return cc.Layer:create()
    end
)
AllStoreStampView.__index = AllStoreStampView
AllStoreStampView.labelDelta = 40

local message = "Stamp_ShopBuy_Message"

function AllStoreStampView:create(viewSize)
 local view = AllStoreStampView.new()
    Drequire("game.shop.stampShop.AllStoreStampView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreStampView:initView()
    self.shopCtl = Drequire("game.shop.ShopMallController").new(140)
    self.costGoodsStr = {}
    -- 规则 描述
    local descShortId = CCCommonUtilsForLua:call("getParamByGroupAndKey", "mall_integration", "type", "140", "desc_short")
    local descId = CCCommonUtilsForLua:call("getParamByGroupAndKey", "mall_integration", "type", "140", "desc")
    local descStr = ""
    if not string.isNilOrEmpty(descShortId) then
        descStr = getLang(descShortId)
    end 
    self.ui.m_lblDescShort:setString(descStr)
    self.ui.m_lblDescNode:setVisible(not string.isNilOrEmpty(descStr))
    self.ui.m_btnInfo:setVisible(not string.isNilOrEmpty(descId))
    self.descId = descId
   
    self:initTableView()
    -- self:updateView()
    self.ui.m_currencyItems:setVisible(false)
    return true
end

function AllStoreStampView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function AllStoreStampView:refreshView(data)
	if not table.isNilOrEmpty( data ) then
        table.sort(data, function(a,b)
            return atoi(a.m_info.order) > atoi(b.m_info.order)
        end)
		self.m_data = data
        local offset = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.m_tableView:setContentOffset(offset)
        end    
	end
end

function AllStoreStampView:updateView()
    local currency = "36011628;36011629"
    if self.shopCtl.m_shoppingMallCurrency and self.shopCtl.m_shoppingMallCurrency ~= "" then
        currency = self.shopCtl.m_shoppingMallCurrency 
    end
    self.ui.m_currencyItems:setVisible(true)

    local costGoodsStr = string.split(currency, ";")
    table.sort(costGoodsStr, function(a,b)
        return atoi(tonumber(a)) < atoi(tonumber(b))
    end)
    self.costGoodsStr = costGoodsStr
    local num = 0
    for k,v in pairs(costGoodsStr) do
        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", v, "icon")..".png"
        local goldSpr = CCLoadSprite:call("createSprite", iconName)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if goldSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
            if num == 0 then
                self.ui.m_bPicNode:addChild(goldSpr)
                self.ui.m_bNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif num == 1 then
                self.ui.m_rPicNode:addChild(goldSpr)
                self.ui.m_rNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif num == 2 then
                self.ui.m_sPicNode:addChild(goldSpr)
                self.ui.m_sNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            end
            num = num + 1
        end
    end
end

function AllStoreStampView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.shop.stampShop.AllStoreStampCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function AllStoreStampView:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 4) or 4
end

function AllStoreStampView:numberOfGridsInCell()
    return 4
end

function AllStoreStampView:gridSizeForTable()
    return 160, 205
end

function AllStoreStampView:onEnter()
    registerScriptObserver(self, self.onBuyClicked, message)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.buyShopBack, self.shopCtl.m_buyShopItemNotifyKey)
    self.shopCtl:getSellItem()
end

function AllStoreStampView:onExit()
    unregisterScriptObserver(self, message)
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
end

function AllStoreStampView:getDataBack()
    local shopTbl = self.shopCtl:getShopItemInfo()
    -- dump(shopTbl, "AllStoreStampView:getDataBack+++")
    self:refreshView(shopTbl)
    self:updateView()
end

function AllStoreStampView:buyShopBack()
    self:getDataBack()

    local buyTbl = self.shopCtl:getLastBuRespData()
    if buyTbl and buyTbl.currObj then
        local costNum = buyTbl.currObj.costNum 
        if not string.isNilOrEmpty(costNum) and tonumber(costNum) > 0 then
            local idx = 1
            for k,v in pairs(self.costGoodsStr) do
                if v == buyTbl.currObj.itemId then
                    local flyStr = "-" .. costNum
                    self:addFlyText(flyStr, self.ui["m_costNode"..idx])
                    break
                end
                idx = idx + 1
            end
        end
    end
end

function AllStoreStampView:onClickInfo()
    local params = {}
	params.title = getLang("102271")
    params.info = getLang(self.descId) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function AllStoreStampView:onBuyClicked(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.shopId and tbl.count then
		self.shopCtl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
	end
end

function AllStoreStampView:addFlyText(flyStr, parentNode)
    self.ui.m_currencyItems:removeChildByTag(58)  
    local label = cc.Label:createWithSystemFont(flyStr, "Helvetica", 22, cc.size(110,50))   
    if label ~= nil then
        label:setTag(58)
        label:setColor(cc.c3b(255, 0, 0))
        local position = ccp(parentNode:getPositionX() + 65, -30)
        label:setPosition(position)
  
        self.ui.m_currencyItems:addChild(label)
        local move_to = cc.MoveTo:create(0.75,ccp(position.x, position.y+30))
        local fade_out = cc.FadeOut:create(0.55)
        label:runAction(cc.Sequence:create(move_to,fade_out))
    end    
end

return AllStoreStampView

