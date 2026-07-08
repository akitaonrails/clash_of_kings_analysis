local ItemExchangeStoreView = class("ItemExchangeStoreView",
    function()
        return PopupBaseView:create()
    end
)
ItemExchangeStoreView.__index = ItemExchangeStoreView

local ShopItemController = nil

function ItemExchangeStoreView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "57208_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
    local view = ItemExchangeStoreView.new()
    local ret = Drequire("game.activity.ItemExchangeStore.ItemExchangeStoreView_ui"):create(view, 0)

    if view:initView() then
        return view
    end
end

function ItemExchangeStoreView:initView()

    -- 活动图
    local adName = "57208_ad.png"
    local adSprSF = CCLoadSprite:call("getSF", adName)
    local spr = cc.Sprite:createWithSpriteFrame(adSprSF)
    if spr == nil then
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    end
    if spr then
        spr:setAnchorPoint(ccp(0, 0))
        self.ui.m_picNode:addChild(spr)
    end
    self:registerTouchFuncs()

    self.ui.txt_content1:setString(getLang("9442012"))-- 9442012=狗年悄然离去，猪年款款而来。活动期间，在商城中购买新春宝箱，可在七天后获得最高价值400%的汇报！祝您新年快乐！
    
   return true
end

function ItemExchangeStoreView:refreshTopItems(  )
    --particle
    self.ui.node_particle:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local plistPath = rootPath .. "skinparticle/chunjie_lingjiang.plist"
    for i=1,7 do
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.node_particle:addChild(particle)
            particle:setPosition(self.ui.node_item:getChildByTag(i):getPosition())
            particle:setVisible(false)
            particle:setTag(i)
        end
        local tempChild = self.ui.node_item:getChildByTag(i)
        CCCommonUtilsForLua:call("setSpriteGray", tempChild, true)
    end
    --控制出现时间
    local itemsTbl = CCCommonUtilsForLua:getPropDictByIdGroup("payuicontrol", "99046")
    if itemsTbl and itemsTbl.k1 then
        local nowTag = 0
        local nextTag = 0
        local tempTbl = string.split(itemsTbl.k1, "|")
        dump(tempTbl, "tempTbltempTbl")
        if tempTbl and #tempTbl == 7 then
            local tempNow = LuaController:call("getWorldTime") * 1000 -- 策划配置，带有时区，不能用getTimeStamp()
            local tempTomorrow = tonumber(GlobalDataCtr.getTomorrowTime() + GlobalDataCtr.getTimeZone()*60*60) * 1000
            Dprint("tempNow, tomorrowTime ", tempNow, tempTomorrow)
            for i=1,7 do
                local tempTbl1 = string.split(tempTbl[i], ";")
                if tempTbl1 and #tempTbl1 == 2 and tempTbl1[1] and tempTbl1[2] then
                    if tonumber(tempTbl1[1]) <= tempNow and (tonumber(tempTbl1[1]) + tonumber(tempTbl1[2]) * 3600 * 1000) > tempNow then
                        nowTag = i
                    end
                    if tonumber(tempTbl1[1]) <= tempTomorrow and (tonumber(tempTbl1[1]) + tonumber(tempTbl1[2]) * 3600 * 1000) > tempTomorrow then
                        nextTag = i
                    end
                end
            end
        end
        if nowTag > 0 then
            local tempChild = self.ui.node_item:getChildByTag(nowTag)
            if tempChild then
                CCCommonUtilsForLua:call("setSpriteGray", tempChild, false)
            end
        end
        if nextTag > 0 and nextTag ~= nowTag then
            local tempChild = self.ui.node_item:getChildByTag(nextTag)
            if tempChild then
                CCCommonUtilsForLua:call("setSpriteGray", tempChild, false)
                local nowParticle = self.ui.node_particle:getChildByTag(nextTag)
                nowParticle:setVisible(true)
            end
        end
    end
end
function ItemExchangeStoreView:onEnter()
    ShopItemController = Drequire("game.shop.ShopItemController").new(22)
    ShopItemController:getSellItem("22")

    self:setTitleName(getLang("9442011"))-- 9442011=欢喜新春，金猪赐福

    --获取数据
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getBuyDataBack, ShopItemController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "ItemExchange_BuyConfirm")
end

function ItemExchangeStoreView:onExit()
    unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "ItemExchange_BuyConfirm")
    ShopItemController = nil
    self:addCountDownUpdater(false)
end

function ItemExchangeStoreView:update(dt)
end

function ItemExchangeStoreView:addCountDownUpdater(flag)
    if self.m_entryCountDownId then 
        self:getScheduler():unscheduleScriptEntry(self.m_entryCountDownId)
        self.m_entryCountDownId = nil
    end
    if not flag then
        self.m_countEndTime = 0
        return
    end
    local difTime = self.m_countEndTime - getTimeStamp()
    if difTime > 0 then -- 倒计时
        self.m_entryCountDownId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCountDown(dt) end, 1.0, false)
    end
    self:updateCountDown(0)
end

function ItemExchangeStoreView:updateCountDown( dt )
    local now = getTimeStamp()
    local difTime = self.m_countEndTime - now
    if difTime >= 0 then -- 倒计时
        self.ui.txt_content2:setString(getLang("9442059", format_time(difTime)))-- 9442059=商品刷新时间：{0}
    else
        if self.m_entryCountDownId then 
            self:getScheduler():unscheduleScriptEntry(self.m_entryCountDownId)
            self.m_entryCountDownId = nil
        end
        ShopItemController:getSellItem("22")
    end
end

function ItemExchangeStoreView:onTouchBegan(x, y)
    return true
end

function ItemExchangeStoreView:onTouchMoved(x, y)
end

function ItemExchangeStoreView:onTouchEnded(x, y)
end

function ItemExchangeStoreView:getDataBack()
    local shopTbl = ShopItemController:getShopItemInfo()
    -- dump(shopTbl, "ItemExchangeStoreView:getDataBack() is: ")
    -- local 
    table.sort(shopTbl, function(a, b) return a.m_display < b.m_display end)
    local tbl = {}
    local now = getTimeStamp() * 1000
    for i, item in pairs(shopTbl) do
        if item and item.m_beginTime and item.m_endTime then
            if tonumber(item.m_beginTime) <= now  and tonumber(item.m_endTime) > now then
                tbl[#tbl + 1] = {
                    data = item, 
                    parent = self.ui.m_listNode,
                }
            end
        end
    end
    self.ui:setTableViewDataSource("m_listTableView", tbl)
    if tbl and #tbl > 0 and tbl[1] then
        self.m_countEndTime = tonumber(tbl[1].data.m_endTime) / 1000
        self:addCountDownUpdater(true)
    end

    self:refreshTopItems() 
end

function ItemExchangeStoreView:getBuyDataBack()
    local offset = self.ui.m_listTableView:getContentOffset()
    self:getDataBack()
    self.ui.m_listTableView:setContentOffset(offset)
end

function ItemExchangeStoreView:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

return ItemExchangeStoreView