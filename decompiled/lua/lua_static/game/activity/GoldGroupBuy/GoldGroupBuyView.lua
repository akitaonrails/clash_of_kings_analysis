local GoldGroupBuyView = class("GoldGroupBuyView",
    function()
        return PopupBaseView:create()
    end
)
GoldGroupBuyView.__index = GoldGroupBuyView

local ShopItemController = Drequire("game.shop.ShopItemController").new()
local GoldGroupBuyController = Drequire("game.activity.GoldGroupBuy.GoldGroupBuyController").new()
-- functionOn pay_user_reward
function GoldGroupBuyView:create()
    local view = GoldGroupBuyView.new()
    Drequire("game.activity.GoldGroupBuy.GoldGroupBuyView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function GoldGroupBuyView:initView()
    self:registerTouchFuncs()

   
    -- self:setTouchEnabled(true)
    -- self:setSwallowsTouches(true)
    -- self.ui.m_listNode:setVisible(false)
    -- self.ui.m_listNode:removeAllChildren()
    -- addTestLayerColor(self.ui.m_listNode)
    -- self:getDataBack() 
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descContentNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    -- self.descNode:setPositionX(320)

    self.ui.m_desLabel:setString(_lang("9440281"))

    local act = ActivityController:call("getActObj", "57186")
    -- 活动图
    if act then
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        self.ui.m_picNode:addChild(spr)
    end
    self.m_leftTime = 0
    utils.attachBackFrom(self,"57186")
    return true
end

function GoldGroupBuyView:onEnter()
    self:setTitleName(getLang("9440009"))
    UIComponent:call("getInstance"):call("showPopupView",8)
    -- 获取数据
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getBuyDataBack, ShopItemController.m_buyShopItemNotifyKey)
    ShopItemController:getSellItem("19")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
    GlobalDataCtr.setGoldButtonByBullionPaymement(false,"m_goldNewNode")
    -- registerScriptObserver(self, self.getRewardBack, self.dataController.getRewardInfoKey)
    -- registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function GoldGroupBuyView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
    -- unregisterScriptObserver(self, self.dataController.getRewardInfoKey)
    -- unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GoldGroupBuyView:update(dt)
    local act = ActivityController:call("getActObj", "57186")
    self.m_leftTime = 0
    if act then
        local endTime = tonumber(act:getProperty("endTime"))
        local offTime = endTime - getWorldTime()
        if offTime > 0 then
            self.ui.m_timeLabel:setString(format_time(offTime))
            self.m_leftTime = offTime
        else
            if endTime == 0 then
                self.m_leftTime = 1
            else
                self.m_leftTime = 0
            end
            self.ui.m_timeLabel:setString(format_time(0))-- PopupViewController:call("removeLastPopupView")
        end
    end
end

function GoldGroupBuyView:onTouchBegan(x, y)
    return true
end

function GoldGroupBuyView:onTouchMoved(x, y)

end

function GoldGroupBuyView:onTouchEnded(x, y)
end

function GoldGroupBuyView:onCleanup()
    GlobalDataCtr.setGoldButtonByBullionPaymement(true,"m_goldNewNode")
end 

function GoldGroupBuyView:getDataBack()
    self.couponData = GoldGroupBuyController:getCouponData()
    local function _touchFunc(beShow, itemId, pos)
        if beShow then
            self.descNode:setVisible(true)
            local name = CCCommonUtilsForLua:getPropById(itemId, "name")
            local content = CCCommonUtilsForLua:getPropById(itemId, "description")
            self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
            local contentSize = self.descNode:getContentSize()
            local newPos = self.ui.m_listTableView:convertToNodeSpace(pos)
            local y = newPos.y + contentSize.height*0.5
            if y < 40 then
                y = 40
            end
            self.descNode:setPositionY(y)
        else
            self.descNode:setVisible(false)
        end
    end

    local function _buyConfirm(shopId, num, useItemId)
        -- dump(shopId, "shopId is: ")
        -- dump(num, "num is: ")
        -- dump(useItemId, "useItemId is: ")
        -- dump("buyConfirm: shopId:"..shopId.." num:"..num.." useItemId is: "..tostring(useItemId))
        if self.m_leftTime <= 0 then
            LuaController:flyHint("", "", getLang(105801))
            return
        end
        local param
        if useItemId and useItemId ~= "" then
            param = {discountItem = tostring(useItemId)}
        end
        ShopItemController:buyShopItem(shopId, num, param)
    end

    local shopTbl = ShopItemController:getShopItemInfo()
    local newTbl = {}
    for key, shopItem in pairs(shopTbl) do
        newTbl[#newTbl+1] = {
            data = shopItem, 
            touchFunc = _touchFunc,
            couponData = self.couponData,
            buyConfirm = _buyConfirm,
        }
    end
    
    self.ui:setTableViewDataSource("m_listTableView", newTbl)
end

function GoldGroupBuyView:getBuyDataBack()
    local offset = self.ui.m_listTableView:getContentOffset()
    self:getDataBack()
    self.ui.m_listTableView:setContentOffset(offset)
    checkTableViewOffsetRange(self.ui.m_listTableView)
end

function GoldGroupBuyView:onClickRecord()
    GoldGroupBuyController:getLevelDayInfo()
    local text = getLang("9440010", GoldGroupBuyController.m_showLevel, GoldGroupBuyController.m_showDay)
    YesNoDialog:show(text)
end

return GoldGroupBuyView



