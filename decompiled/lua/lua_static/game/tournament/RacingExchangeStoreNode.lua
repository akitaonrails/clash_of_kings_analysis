local RacingExchangeStoreNode = class("RacingExchangeStoreNode", cc.Node)
local TournamentControllerInst = TournamentControllerInst
local cow = 2

function RacingExchangeStoreNode:create(viewSize,ctr, params)
    TournamentControllerInst = ctr
    local node = RacingExchangeStoreNode.new(viewSize)
    node.m_fromRacingExchange = params and params.fromRacingExchange == true
    if node:initNode() then return node end
end

function RacingExchangeStoreNode:ctor(viewSize)
    self.viewSize = viewSize
    self.shopCtrl = self:getShopCtrl() or TournamentControllerInst:getExchangeStroeIns()
    self.initFinish = false
    self.refreshTime = 0
end

function RacingExchangeStoreNode:getShopCtrl(  )
end

function RacingExchangeStoreNode:isFromRacingExchange()
    return self.m_fromRacingExchange == true
end

function RacingExchangeStoreNode:isRacingExchangeUnlockOpen()
    return self:isFromRacingExchange() and CCCommonUtilsForLua:isFunOpenByKey("ladder_mall_buy_unlock_day")
end

function RacingExchangeStoreNode:isRacingExchangeSortOpen()
    return self:isRacingExchangeUnlockOpen()
end

function RacingExchangeStoreNode:initNode()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.viewSize)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self:addChild(self.m_tableView)

    registerNodeEventHandler(self)
    self.shopCtrl:getSellItem()

    return true
end

function RacingExchangeStoreNode:updateNode()
    self.itemData = self.shopCtrl:getShopItemInfo()
    if self:isRacingExchangeSortOpen() then
        self:sortRacingExchangeItems()
    end
    local originOffset 
    if self.initFinish then 
        originOffset = self.m_tableView:getContentOffset()
    end
    self.m_tableView:reloadData()
    if originOffset then self.m_tableView:setContentOffset(originOffset) end

    self.initFinish = true
    self.refreshTime = self.shopCtrl:getShopRefreshTime()
    CCSafeNotificationCenter:postNotification("ladder_data_store_cd_change")
end

function RacingExchangeStoreNode:getRacingExchangeItemSortGroup(item)
    local info = item and item.m_info
    if not info then
        return 99
    end

    local unlockTime = tonumber(info.unlockTime) or 0
    if unlockTime > 0 and unlockTime / 1000 > getTimeStamp() then
        return 3
    end

    local curGrade = TournamentControllerInst:getCurrentRaceData("curGrade")
    local phaseId = atoi(TournamentControllerInst:getPhaseId(curGrade))
    local levelLimit = tonumber(item:getItemSellLevel()) or 0
    if phaseId >= levelLimit then
        return 1
    end

    return 2
end

function RacingExchangeStoreNode:sortRacingExchangeItems()
    if table.isNilOrEmpty(self.itemData) then
        return
    end

    table.sort(self.itemData, function(a, b)
        local groupA = self:getRacingExchangeItemSortGroup(a)
        local groupB = self:getRacingExchangeItemSortGroup(b)
        if groupA ~= groupB then
            return groupA < groupB
        end

        local unlockTimeA = tonumber(a.m_info and a.m_info.unlockTime) or 0
        local unlockTimeB = tonumber(b.m_info and b.m_info.unlockTime) or 0
        if unlockTimeA ~= unlockTimeB then
            return unlockTimeA < unlockTimeB
        end

        local orderA = tonumber(a.m_info and a.m_info.order) or 1
        local orderB = tonumber(b.m_info and b.m_info.order) or 1
        if orderA ~= orderB then
            return orderA < orderB
        end

        local targetIdA = tonumber(a.m_info and a.m_info.targetId) or 0
        local targetIdB = tonumber(b.m_info and b.m_info.targetId) or 0
        return targetIdA < targetIdB
    end)
end

function RacingExchangeStoreNode:getRefreshTime()
    return self.refreshTime
end

function RacingExchangeStoreNode:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function RacingExchangeStoreNode:onEnter()
    registerScriptObserver(self, self.onConfirmBuy, "RacingExchangeStore_BuyConfirm")
    registerScriptObserver(self, self.updateNode, self.shopCtrl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.updateNode, self.shopCtrl.m_buyShopItemNotifyKey)
end

function RacingExchangeStoreNode:onExit()
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "RacingExchangeStore_BuyConfirm")
end

function RacingExchangeStoreNode:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell.m_storeNodeOwner = self
        cell:refreshCell(self.itemData[idx + 1], idx)
	else
        cell = Drequire("game.tournament.RacingExchangeStoreItem"):create(TournamentControllerInst)
        cell.m_storeNodeOwner = self
        cell:refreshCell(self.itemData[idx + 1], idx)
	end

	return cell
end

function RacingExchangeStoreNode:numberOfCellsInTableView(tabView)
	return math.ceil(#self.itemData / cow)
end

function RacingExchangeStoreNode:numberOfGridsInCell()
	return cow
end

function RacingExchangeStoreNode:gridSizeForTable(tabView, idx)
	return 315, 218
end

return RacingExchangeStoreNode

