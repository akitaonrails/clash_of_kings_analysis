-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 商店view

local SmashGoldCoinsNewShop = class("SmashGoldCoinsNewShop", PopupBaseView)

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SmashGoldCoinsNewShop:ctor(mallId)
    utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsNewShop.ccbi",0,nil,true,
    {"onCloseButtonClick","onGoMainView"})
	self:initView(mallId)
    self:registerTouchFuncs()
end

function SmashGoldCoinsNewShop:initView(mallId)
    mallId = mallId or 130
    self.shopCtl = Drequire("game.shop.ShopMallController").new(mallId)
    self.ui.m_titleTxt:setString(getLang('52511224'))
	self:initTableView()
    self:updateView()
    self:resetTicketIcon()
    
     self.endTime = self:getMgrIns():getActivityEndAt() -  getTimeStamp()
     if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    self:updateTime()

	return true
end

function SmashGoldCoinsNewShop:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SmashGoldCoins.SmashGoldCoinsMgr").getInstance()
    end
    return self.m_mgrIns
end

function SmashGoldCoinsNewShop:getRewardItemId()
    -- 道具Id
    local rewardItemId = self:getMgrIns():getCurDataMem('rewardItem')
    return rewardItemId
end

function SmashGoldCoinsNewShop:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_smash_goldcoins_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function SmashGoldCoinsNewShop:onExit()
    unregisterScriptObserver(self, "on_smash_goldcoins_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

      if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SmashGoldCoinsNewShop:updateTime()
  --182078=剩余时间:{0}
  if self.endTime >= 0 then
    self.ui.m_pLabelTime:setString(getLang("140485")..format_time(self.endTime))
    self.endTime = self.endTime  - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
  end
end

function SmashGoldCoinsNewShop:refreshView(data)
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

function SmashGoldCoinsNewShop:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    self:refreshView(shopTbl)
end

function SmashGoldCoinsNewShop:updateView()
    self:resetTicketNum()
    self:getMgrIns():getEvent('refreshViewEvent'):emit()
end

function SmashGoldCoinsNewShop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

function SmashGoldCoinsNewShop:onTouchBegan(x, y)
   
end

function SmashGoldCoinsNewShop:onTouchMoved(x, y)
end

function SmashGoldCoinsNewShop:onTouchEnded(x, y)

end

function SmashGoldCoinsNewShop:onCloseButtonClick()
    self:closeSelf()
end


function SmashGoldCoinsNewShop:onGoMainView()
     local libaoIds = self:getMgrIns():getCurDataMem('exchangeIds')
    local exchangeTbl = string.split(libaoIds, ',')
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsLibao"):create(exchangeTbl)
    PopupViewController:addPopupView(view)
end 
function SmashGoldCoinsNewShop:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function SmashGoldCoinsNewShop:initTableView( )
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

function SmashGoldCoinsNewShop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsNewShopCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function SmashGoldCoinsNewShop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 2) or 2
end

function SmashGoldCoinsNewShop:numberOfGridsInCell()
    return 3
end

function SmashGoldCoinsNewShop:gridSizeForTable()
    return 208, 260
end

function SmashGoldCoinsNewShop:resetTicketIcon()
    local rewardItemId = self:getRewardItemId()
    utils.resetItemIcon(self.ui.m_rewardItemSpr,rewardItemId)
end

function SmashGoldCoinsNewShop:resetTicketNum()
    local rewardItemId = self:getRewardItemId()
    local currComp1 = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,rewardItemId)
    self.ui.m_rewardICoinNum:setString('x'..currComp1:getNum())
end

return SmashGoldCoinsNewShop