-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 商店Cell

local ScoreMallShopCell = class("ScoreMallShopCell", cc.TableViewCell)
function ScoreMallShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallShopCell.ccbi",0,nil,true,
    {'onBtnBuy'})
end

function ScoreMallShopCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallShopCell:refreshCell( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_info = info
    local buttonEnabled = true
    local shopData = info
    local createDataItemType = shopData:getItemType() or 0
    local itemId = shopData:getBuyItemId()
    local startNum = shopData:getItemSellPrice()
    local currId = shopData:getCurrencyId()
    local targetId = shopData:getShopTargetId()
    local itemNum = atoi(shopData.m_info.itemNum)
    local allCanBuyNum = shopData:getAllCanBuyNum()
    local hasBuyNum = shopData:getHasBuyNum()
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = itemNum
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 75, nil, self.ui.m_numLabel1, nil, true)
    self.m_itemId = itemId
    self.m_id = targetId
    self.m_itemNum = itemNum
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", currId, "icon")..".png"
    self.moneyIcon = iconName

    local tinfo = ToolController:call("getToolInfoForLua", atoi(currId))
    local myItemCount = tinfo and tinfo:call("getCNT") or 0
    self.m_itemCount = myItemCount
    local leftCanBuyNum = allCanBuyNum - hasBuyNum
    if startNum and startNum > 0 then
        self.m_nowValue = startNum
        local tmpCanbuy = math.floor(myItemCount / startNum)
        self.m_canBuyNum = math.min(tmpCanbuy, math.max(0, leftCanBuyNum))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang('132486', startNum))   --132486=积分:{0}
    end
    self.m_allCanBuyNum = allCanBuyNum
    self.m_leftCanBuyNum = leftCanBuyNum

    local star = atoi(shopData.m_info.star) + 1
    local pos_x = math.mod(star, 2) == 0 and 85 or 75 
    self.ui.m_starBase:setPositionX(pos_x)
    for i = 1, 5 do
        self.ui['m_star'..i]:setVisible(i <= star)
    end
    self.m_star = star

    local limitStr = table.concat({info.m_info.alreadyBuyTimes, '/', info.m_info.buyTimes})
    self.ui.m_limitNum:setString(limitStr)
    local limitBuy = allCanBuyNum <= hasBuyNum
    self.ui.m_btnBuy:setEnabled(not limitBuy)
end

function ScoreMallShopCell:onCleanup( )
end

function ScoreMallShopCell:onBtnBuy()
    if self.m_star > self:getMgrIns():getCurStar() then
        -- 138666=等级不足
        LuaController:flyHint("", "", getLang('138666'))
        return
    end
    if self.m_itemId and self.m_nowValue > 0 then   --and self.m_canBuyNum > 0 then
        local params = {}
        params.itemId = self.m_itemId
        params.maxNum = self.m_canBuyNum > 0 and self.m_canBuyNum or 1
        params.hasNum = self.m_itemCount
        params.messagePosted = "on_score_mall_shop_buy"
        params.singlePoint = self.m_nowValue
        params.moneyIcon = self.moneyIcon
        params.id = self.m_id
        params.iconNum = self.m_itemNum
        local view = Drequire("game.ScoreMall.ScoreMallConfirm"):create(params)
        PopupViewController:addPopupView(view)
        view.ui.m_useBtn:setEnabled(self.m_canBuyNum > 0)
        -- refresh(byte) 商品的刷新规则 1不重置 2每周重置 3每日重置 5每月重置
        -- 380025=兑换限制：{0}次/月
        -- 380026=兑换限制：{0}次/日
        -- 380027=兑换限制：{0}次/周
        -- 380024=剩余可兑换数量
        local txtTbl = {
            ['2'] = '380027',
            ['3'] = '380026',
            ['5'] = '380025',
        }
        local description = CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_itemId, "description")
        local refreshType = self.m_info.m_info.refresh
        local refreshText = txtTbl[refreshType]
        local titleStr = getLang(description) .. '\n'
        if not string.isNilOrEmpty(refreshText) then
            titleStr = table.concat({titleStr, '\n', getLang(refreshText, self.m_allCanBuyNum)})
        end
        titleStr = table.concat({titleStr, '\n', getLang('380024'),':', self.m_leftCanBuyNum})
        view.ui.m_titleLabel:setString(titleStr)
    end
end

return ScoreMallShopCell