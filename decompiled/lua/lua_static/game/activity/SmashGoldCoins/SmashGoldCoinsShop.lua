-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 商店view

local SmashGoldCoinsShop = class("SmashGoldCoinsShop", PopupBaseView)

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SmashGoldCoinsShop:ctor(mallId)
    utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsShop.ccbi",0,nil,true,
    {"onCloseButtonClick"})
	self:initView(mallId)
    self:registerTouchFuncs()
end

function SmashGoldCoinsShop:initView(mallId)
    mallId = mallId or 130
    self.shopCtl = Drequire("game.shop.ShopMallController").new(mallId)
    self.ui.m_titleTxt:setString(getLang('52511224'))
	self:initTableView()
    self:updateView()
    self:resetTicketIcon()
	return true
end

function SmashGoldCoinsShop:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SmashGoldCoins.SmashGoldCoinsMgr").getInstance()
    end
    return self.m_mgrIns
end

function SmashGoldCoinsShop:getRewardItemId()
    -- 道具Id
    local rewardItemId = self:getMgrIns():getCurDataMem('rewardItem')
    return rewardItemId
end

function SmashGoldCoinsShop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_smash_goldcoins_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function SmashGoldCoinsShop:onExit()
    unregisterScriptObserver(self, "on_smash_goldcoins_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function SmashGoldCoinsShop:refreshView(data)
	if not table.isNilOrEmpty( data ) then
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

function SmashGoldCoinsShop:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    self:refreshView(shopTbl)
end

function SmashGoldCoinsShop:updateView()
    self:resetTicketNum()
    self:getMgrIns():getEvent('refreshViewEvent'):emit()
end

function SmashGoldCoinsShop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

function SmashGoldCoinsShop:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function SmashGoldCoinsShop:onTouchMoved(x, y)
end

function SmashGoldCoinsShop:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function SmashGoldCoinsShop:onCloseButtonClick()
    self:closeSelf()
end

function SmashGoldCoinsShop:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function SmashGoldCoinsShop:initTableView( )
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
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function SmashGoldCoinsShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function SmashGoldCoinsShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 2) or 2
end

function SmashGoldCoinsShop:numberOfGridsInCell()
    return 2
end

function SmashGoldCoinsShop:gridSizeForTable()
    return 275, 218
end

function SmashGoldCoinsShop:resetTicketIcon()
    local rewardItemId = self:getRewardItemId()
    utils.resetItemIcon(self.ui.m_rewardItemSpr,rewardItemId)
end

function SmashGoldCoinsShop:resetTicketNum()
    local rewardItemId = self:getRewardItemId()
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.ui.m_rewardICoinNum:setString('x'..currComp1:getNum())
end

return SmashGoldCoinsShop