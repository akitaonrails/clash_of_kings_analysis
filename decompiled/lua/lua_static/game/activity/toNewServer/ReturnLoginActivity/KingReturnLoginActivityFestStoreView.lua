local KingReturnLoginActivityFestStoreView = class("KingReturnLoginActivityFestStoreView",
    function()
        return PopupBaseView:create()
    end
)
KingReturnLoginActivityFestStoreView.__index = KingReturnLoginActivityFestStoreView

local GoldGroupBuyController = Drequire("game.activity.GoldGroupBuy.GoldGroupBuyController").new()

function KingReturnLoginActivityFestStoreView:create(params)
    local view = KingReturnLoginActivityFestStoreView.new()
    local ret = Drequire("game.activity.FestivalStore.FestivalStoreView_ui"):create(view, 8)

    if view:initView(params) then
        return view
    end
end

--设置需要进入的子页
function KingReturnLoginActivityFestStoreView:setOpenParams(openParams)
    self.openParams = openParams
end

function KingReturnLoginActivityFestStoreView:showDetailByOpenParams( )
    if not self.openParams then 
        return false
    end
    local openId = self.openParams.mainViewId
    if not openId then 
        self.openParams = nil 
        return false
    end
    local JumpPageController = Drequire("game.JumpPageController")
    if tonumber(openId) == JumpPageController.ActView57189_SubPage_HaoHuaShop then 
        self:showDetail(true)
        self.openParams = nil 
        return true
    end
    self.openParams = nil 
    return false
end

function KingReturnLoginActivityFestStoreView:initView(params)
   self:registerTouchFuncs()
   self.ShopMallController = Drequire("game.shop.ShopMallController").new(101)
   -- self.actObj = params.actObj
   self.activityId = params.activityId
   return true
end

function KingReturnLoginActivityFestStoreView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView_Default", "game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityFestStoreCell", 1, 10, "FestivalStoreCell")
    TableViewSmoker:createView(self.ui, "m_listTableView_Luxury", "game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityFestStoreCell", 1, 10, "FestivalStoreCell")
end

function KingReturnLoginActivityFestStoreView:onEnter()
    dump("KingReturnLoginActivityFestStoreView:onEnter !!!!!!!!!")
    local act = ActivityController:call("getActObj", self.activityId)
    self:setTitleName(act:getProperty("name"))
    UIComponent:call("getInstance"):call("showPopupView", 8)

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()

    -- 获取数据
    registerScriptObserver(self, self.getDataBack, self.ShopMallController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getBuyDataBack, self.ShopMallController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "FestivalStore_BuyConfirm")

    self:TryGetData()
    if not self:showDetailByOpenParams() then
        self:showDetail(false)
    end
end

function KingReturnLoginActivityFestStoreView:onExit()
    dump("KingReturnLoginActivityFestStoreView:onExit !!!!!!!!!")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, self.ShopMallController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.ShopMallController.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "FestivalStore_BuyConfirm")
end

function KingReturnLoginActivityFestStoreView:update(dt)
    local act = ActivityController:call("getActObj", self.activityId)
    if act then
        local endTime = tonumber(act:getProperty("endTime"))
        local offTime = endTime - getWorldTime()
        if offTime > 0 then
            self.ui.m_timeLabel:setString(format_time(offTime))
        else
            self.ui.m_timeLabel:setString(format_time(0))-- PopupViewController:call("removeLastPopupView")
        end
    end
end

function KingReturnLoginActivityFestStoreView:onTouchBegan(x, y)
    return true
end

function KingReturnLoginActivityFestStoreView:onTouchMoved(x, y)

end

function KingReturnLoginActivityFestStoreView:onTouchEnded(x, y)
end

function KingReturnLoginActivityFestStoreView:getDataBack()
    dump("KingReturnLoginActivityFestStoreView:getDataBack !~~~~~")
    local shopTbl = self.ShopMallController:getShopItemInfo()
    local defaultShopData = {}
    local luxuryShopData = {}
    self.ui.m_timeNode:setVisible(true)
    -- sort by display
    -- table.sort(shopTbl, function(a, b) return tonumber(a.m_display) < tonumber(b.m_display) end)
    for key, shopItem in pairs(shopTbl) do
        -- local info = {
        --         data = shopItem, 
        --         parent = self.ui.m_listNode,
        --     }
        if shopItem.m_info.type == 1 then
            defaultShopData[#defaultShopData + 1] = shopItem
            self.defaultItemID = shopItem:getCurrencyId()
        else
            luxuryShopData[#luxuryShopData + 1] = shopItem
            self.luxuryItemID = shopItem:getCurrencyId()
        end
        --end
    end
    -- dump(defaultShopData, "KingReturnLoginActivityFestStoreView:getDataBack() defaultShopData is: ")
    -- dump(luxuryShopData, "KingReturnLoginActivityFestStoreView:getDataBack() luxuryShopData is: ")

    -- 设置列表显示内容
    self.ui:setTableViewDataSource("m_listTableView_Default", defaultShopData)
    self.ui:setTableViewDataSource("m_listTableView_Luxury", luxuryShopData)

    self:UpdateConsumeItemIconAndCount()
end

function KingReturnLoginActivityFestStoreView:UpdateConsumeItemIconAndCount()
    local consumItemID = (self.ui.m_listTableView_Default:isVisible() == true) and self.defaultItemID or self.luxuryItemID
    if consumItemID == nil then
        return
    end

    comumeItemID = tonumber(consumItemID)
    if comumeItemID > 0 then
        self.ui.m_itemPicNode:removeAllChildren()
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemPicNode:addChild(icon)

        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_itemNumLabel:setString('X' .. count)
    end
end

function KingReturnLoginActivityFestStoreView:getBuyDataBack()
    dump("KingReturnLoginActivityFestStoreView:getBuyDataBack ")
    local offset1 = self.ui.m_listTableView_Default:getContentOffset()
    local offset2 = self.ui.m_listTableView_Luxury:getContentOffset()
    self:getDataBack()
    self.ui.m_listTableView_Default:setContentOffset(offset1)
    self.ui.m_listTableView_Luxury:setContentOffset(offset2)

    self:UpdateConsumeItemIconAndCount()
end

function KingReturnLoginActivityFestStoreView:onDefaultButtonClick()
    self:showDetail(false)    
    self:UpdateConsumeItemIconAndCount()
end

function KingReturnLoginActivityFestStoreView:onLuxuryButtonClick()
    self:showDetail(true)
    self:UpdateConsumeItemIconAndCount()
end

function  KingReturnLoginActivityFestStoreView:TryGetData()
    -- self.ShopMallController:getSellItem("21")
   self.ShopMallController:getSellItem()
end

function KingReturnLoginActivityFestStoreView:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.ShopMallController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function KingReturnLoginActivityFestStoreView:showDetail(isDefaultOrLuxury)
    -- dump(isDefaultOrLuxury, "KingReturnLoginActivityFestStoreView:showDetail isDefaultOrLuxury is:")
    if (isDefaultOrLuxury) then
        self.ui.m_defaultButton:setEnabled(true)
        self.ui.m_luxuryButton:setEnabled(false)
    else
        self.ui.m_defaultButton:setEnabled(false)
        self.ui.m_luxuryButton:setEnabled(true)
    end

    if(isDefaultOrLuxury) then
        self.ui.m_listTableView_Default:setVisible(false)
        self.ui.m_listTableView_Luxury:setVisible(true)
    else
        self.ui.m_listTableView_Default:setVisible(true)
        self.ui.m_listTableView_Luxury:setVisible(false)
    end

    local act = ActivityController:call("getActObj", self.activityId)

    -- 活动图
    if act then
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        local size = self.ui.m_picNode:getContentSize()

        local clipNode = CCClipNode:call("create", size.width, size.height)
        clipNode = tolua.cast(clipNode, "cc.Node")

        self.ui.m_picNode:addChild(clipNode)

        spr:setPosition(cc.p(size.width * 0.5, size.height * 0.5))
        clipNode:addChild(spr)
    end
    
    -- 两个按钮的文字
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_defaultButton, getLang("9440072"));
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_luxuryButton, getLang("9440073"));
end

function KingReturnLoginActivityFestStoreView:onClickRecord()
    local text = getLang("4250196")
    YesNoDialog:show(text)
end

return KingReturnLoginActivityFestStoreView



