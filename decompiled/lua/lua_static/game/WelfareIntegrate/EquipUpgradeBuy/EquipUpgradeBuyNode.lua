-- @Author:fenghaibin 
-- @Date: 2021-04-16
-- @Description: 装备狂欢特惠  reward node
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyNode")
local EquipUpgradeBuyNode = class("EquipUpgradeBuyNode", superClass)

function EquipUpgradeBuyNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

return EquipUpgradeBuyNode