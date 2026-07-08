-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 商店view

local FiveDragonsBlessingShop = class("FiveDragonsBlessingShop", PopupBaseView)

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function FiveDragonsBlessingShop:ctor(mallId)
    utils.getExtendClass( "Template_ui" ):create(self,"FiveDragonsBlessingShop.ccbi",0,nil,true,
    {"onCloseButtonClick",'onAddClick'})
	self:initView(mallId)
    self:registerTouchFuncs()
end

function FiveDragonsBlessingShop:initView(mallId)
    mallId = mallId or 138
    self.shopCtl = Drequire("game.shop.ShopMallController").new(mallId)
    self.ui.m_titleTxt:setString(getLang('52512539'))
	self:initTableView()
    self:updateView()
    -- self:resetTicketIcon()
	return true
end

function FiveDragonsBlessingShop:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FiveDragonsBlessing.FiveDragonsBlessingMgr").getInstance()
    end
    return self.m_mgrIns
end

function FiveDragonsBlessingShop:getRewardItemId()
    -- 道具Id
    local rewardItemId = self:getMgrIns():getCurDataMem('rewardItem')
    return rewardItemId
end

function FiveDragonsBlessingShop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_five_dragon_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function FiveDragonsBlessingShop:onExit()
    unregisterScriptObserver(self, "on_five_dragon_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function FiveDragonsBlessingShop:refreshView(data)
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

function FiveDragonsBlessingShop:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    self:refreshView(shopTbl)
end

function FiveDragonsBlessingShop:updateView()
    self:resetTicketNum()
end

function FiveDragonsBlessingShop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

function FiveDragonsBlessingShop:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function FiveDragonsBlessingShop:onTouchMoved(x, y)
end

function FiveDragonsBlessingShop:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function FiveDragonsBlessingShop:onCloseButtonClick()
    self:closeSelf()
end

function FiveDragonsBlessingShop:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FiveDragonsBlessingShop:initTableView( )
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

function FiveDragonsBlessingShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.FiveDragonsBlessing.FiveDragonsBlessingShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function FiveDragonsBlessingShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 2) or 2
end

function FiveDragonsBlessingShop:numberOfGridsInCell()
    return 2
end

function FiveDragonsBlessingShop:gridSizeForTable()
    return 265, 175
end

function FiveDragonsBlessingShop:resetTicketIcon()
    local cur_id = self:getMgrIns():getCurrId()
    utils.resetItemIcon(self.ui.m_rewardItemSpr,cur_id)
end

function FiveDragonsBlessingShop:resetTicketNum()
    local cur_id = self:getMgrIns():getCurrId()
    self.ui.m_rewardICoinNum:setString(getLang('52512540',atoi(utils.getItemNum(cur_id))))
end

function FiveDragonsBlessingShop:onAddClick(pSender)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    local view = Drequire("game.activity.FiveDragonsBlessing.FiveDragonsBlessingExchange"):create()
    PopupViewController:addPopupView(view)
end

return FiveDragonsBlessingShop