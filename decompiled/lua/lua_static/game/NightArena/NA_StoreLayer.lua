--[[ 
    决战暗影岛商店
    @author: Awen
 ]]
local NA_StoreLayer = class('NA_StoreLayer', cc.Layer)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_StoreLayer:ctor(viewSize)
    Drequire("game.knightActivity.mall.KnightActStoreView_ui"):create(self, 0, viewSize)
    self:initView()
end

function NA_StoreLayer:initView()
    self.currIcon = "nightarena_24.png"
    self.descrip = "52045454"   --52045454={0}后清空暗影币！请及时使用
    self.notifyKey = "NA_Store_BuyConfirm"
    self.endTime = atoi(NA_Controller.RestTime)
    self.shopCtrl = require("game.shop.ShopMallController").new(129)

    local spr = CCLoadSprite:createSprite(self.currIcon)
    CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 40)
    self.ui.m_itemPicNode:addChild(spr)

    self.shopCtrl:getSellItem()
    if self.endTime == 0 then
        self.ui.m_decripLabel:setString(getLang(self.descrip))
    else
        self:updateView()
    end
end

function NA_StoreLayer:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.NightArena.NA_StoreCell", 1, 10, "FestivalStoreCell")
end

function NA_StoreLayer:updateUI()
    if atoi(self.totalCost) > 0 then
        NA_Controller.ShopScore = math.max(NA_Controller.ShopScore - self.totalCost, 0)
    end
    self.ui.m_itemNumLabel:setString('x' .. NA_Controller.ShopScore)
    self.itemData = self.shopCtrl:getShopItemInfo()
    for _, data in ipairs(self.itemData) do
        data.notifyKey = self.notifyKey
        data.currIcon = self.currIcon
        data.currCnt = NA_Controller.ShopScore
    end

    --崔家豪修改
    if self.ui.m_listTableView and self.offset ~= nil then
		self.offset = self.ui.m_listTableView:getContentOffset()
	end

    self.ui:setTableViewDataSource("m_listTableView", self.itemData)

    --崔家豪修改
    if self.offset then
		-- self.ui.m_listTableView:setContentOffset(self.offset)        
        local maxOffset = 0
        local minOffset = self.ui.m_listNode:getContentSize().height - self.ui.m_listTableView:getContentSize().height
        
        if self.offset.y > maxOffset then
            self.offset.y = maxOffset
        end
        if self.offset.y < minOffset then
            self.offset.y = minOffset
        end
        self.ui.m_listTableView:setContentOffset(cc.p(0, self.offset.y))
	else
		self.offset = self.ui.m_listTableView:getContentOffset()
	end
    
    

end

function NA_StoreLayer:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        local count = atoi(tbl.count)
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), count)
        self.totalCost = count * atoi(tbl.singlePoint)
    end
    
    

end

function NA_StoreLayer:updateView()
    local delta = self.endTime - getTimeStamp()
    if delta > 0 then
        self.ui.m_decripLabel:setString(getLang(self.descrip, format_time(delta)))
    else
        self.ui.m_decripLabel:setString("")
    end
end

function NA_StoreLayer:onEnter()
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, self.notifyKey)
    if self.endTime > 0 then
        if self.scheduler then
            self:getScheduler():unscheduleScriptEntry(self.scheduler)
        end
        self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
    end
end

function NA_StoreLayer:onExit()
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, self.notifyKey)
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

return NA_StoreLayer