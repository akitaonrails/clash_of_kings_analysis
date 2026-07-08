-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local WorldCupCompetitionShopCell = class("WorldCupCompetitionShopCell", superCell)

function WorldCupCompetitionShopCell:create()
    return WorldCupCompetitionShopCell:new()
end

function WorldCupCompetitionShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyCatShopCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_unstable_shop_buy'
    self.ui.m_numNode:setPositionY(-30)
end

function WorldCupCompetitionShopCell:showOther()
    local info = self.m_info.m_info
    local itemNumTxt = table.concat({'x',atoi(info.itemNum)})
    self.ui.m_itemNum:setString(itemNumTxt)
    self.ui.m_desLabel:setVisible(false)

    -- 道具不足时置灰购买按钮
    local shopData = self.m_info
    local comumeItemID = tonumber(shopData:getCurrencyId())
    local isGray = false
    if comumeItemID and comumeItemID > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo then
            local price = tonumber(shopData:getItemSellPrice()) or 0
            local count = tinfo:call("getCNT") or 0
            isGray = count < price
        end
    end
    if isGray then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_buyButton, true)
        if self.ui.m_itemNumLabel then
            self.ui.m_itemNumLabel:setColor(cc.c3b(255, 80, 80))
        end
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_buyButton, false)
        if self.ui.m_itemNumLabel then
            self.ui.m_itemNumLabel:setColor(cc.c3b(255, 255, 255))
        end
    end
end

function WorldCupCompetitionShopCell:onBuyButtonClick()
    local shopData = self.m_info
    local comumeItemID = tonumber(shopData:getCurrencyId())
    local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
    if tinfo == nil then
        return
    end
    local price = tonumber(shopData:getItemSellPrice())
    local count = tinfo:call("getCNT")
    if count < price then
        if CCCommonUtilsForLua:isFunOpenByKey("unstable_atom_mall_skip") then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(shopData:getCurrencyId()))
            PopupViewController:addPopupView(view)
        else
            LuaController:flyHint("", "", getLang('52045669',tinfo:call('getName')))
        end
        return
    end
    local maxBuyMoney = math.max(1, math.floor(count / price))

    local UnstableShopConfirm = Drequire("game.shop.UnstableShop.UnstableShopConfirm")
    local params = {}
    params.itemId = shopData:getBuyItemId()
    local maxNum = shopData:getBuyCount()
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    params.messagePosted = self.messagePosted
    params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(shopData:getCurrencyId()))
    params.id = shopData:getShopTargetId()
    params.iconNum = atoi(shopData.m_info.itemNum)

    local view = UnstableShopConfirm:create(params)
    PopupViewController:addPopupView(view)
end

return WorldCupCompetitionShopCell