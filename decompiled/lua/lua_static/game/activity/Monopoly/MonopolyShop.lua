-- @Author: yanwei
-- @Date: 2022-06-27 17:03:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-27 17:03:41
-- 大富翁商店
local BaseShop = Drequire('game.activity.SmashGoldCoins.SmashGoldCoinsShop')
local MonopolyShop = class('MonopolyShop', BaseShop)

function MonopolyShop:initView(mallId)
    local res = BaseShop.initView(self, mallId)
    self.ui.m_titleTxt:setString(getLang('351402'))--351402=兑换商店
    return res
end

function MonopolyShop:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = MonopolyController:getInstance()
    end
    return self.m_mgrIns
end

function MonopolyShop:getRewardItemId()
    -- 道具Id
    local rewardItemId = self:getMgrIns():getActivityPanelByProp('para9')
    return rewardItemId
end

function MonopolyShop:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    -- sort
    table.sort(shopTbl, function (a,b)
        -- 买完的排到最后
        local a_canBuyNum = a:getAllCanBuyNum()
        local a_canBuy = a_canBuyNum>0
        local a_hasBuyNum = a:getHasBuyNum()
        local a_max = a_canBuy and a_hasBuyNum>=a_canBuyNum
        local b_canBuyNum = b:getAllCanBuyNum()
        local b_canBuy = b_canBuyNum>0
        local b_hasBuyNum = b:getHasBuyNum()
        local b_max = b_canBuy and b_hasBuyNum>=b_canBuyNum
        if (a_max or b_max) and not (a_max and b_max) then
            if a_max then
                return false
            end
            return true
        end
        if a.m_info.order == b.m_info.order then
            return tonumber(a.m_info.targetId) < tonumber(b.m_info.targetId)
        else
            return a.m_info.order < b.m_info.order
        end
    end)
    self:refreshView(shopTbl)
end

function MonopolyShop:onCleanup()
    self:getMgrIns():getEvent(Events.MonopolyUpdateStroreItem):emit()
end

return MonopolyShop