local MSG_TOOL_CHANGE = "msg.tool.change"
local PubgStoreLayer = class('PubgStoreLayer', cc.Layer)

function PubgStoreLayer:ctor(viewSize, params)
    self.mallId = params.mallId
    self.itemId = params.itemId --道具ID
    self.descrip = params.descrip
    self.notifyKey = params.notifyKey
    self.endTime = atoi(params.endTime)

    Drequire("game.knightActivity.mall.KnightActStoreView_ui"):create(self, 0, viewSize)
    self.shopCtrl = Drequire("game.shop.ShopMallController").new(self.mallId)
    self:initView()
end

function PubgStoreLayer:initView()
    self:updateNumber()
    self.shopCtrl:getSellItem()
    if self.endTime == 0 then
        self.ui.m_decripLabel:setString(getLang(self.descrip))
    else
        self.ui.m_decripLabel:setString("")
    end
end

function PubgStoreLayer:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.Battlefield.room.PubgStoreCell", 1, 10, "FestivalStoreCell")
end

function PubgStoreLayer:updateNumber()
    local comumeItemID = tonumber(self.itemId)
    if comumeItemID > 0 then
        CCCommonUtilsForLua:createGoodsIcon(tostring(comumeItemID), self.ui.m_itemPicNode, cc.size(36, 36))
        self.ui.m_itemPicNode:removeChildByTag(GOODS_BG_TAG)

        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_itemNumLabel:setString('X' .. count)
    end
end

function PubgStoreLayer:updateUI()
    self.itemData = self.shopCtrl:getShopItemInfo()
    for _, data in ipairs(self.itemData) do
        data.notifyKey = self.notifyKey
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

function PubgStoreLayer:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function PubgStoreLayer:updateView()
    local delta = self.endTime - getTimeStamp()
    if delta > 0 then
        self.ui.m_decripLabel:setString(getLang(self.descrip, format_time(delta)))
    else
        self.ui.m_decripLabel:setString("")
    end
end

function PubgStoreLayer:onEnter()
    registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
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

function PubgStoreLayer:onExit()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, self.notifyKey)
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

return PubgStoreLayer