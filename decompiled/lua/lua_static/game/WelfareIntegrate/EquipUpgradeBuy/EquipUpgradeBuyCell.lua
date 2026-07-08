-- @Author:fenghaibin 
-- @Date: 2021-04-16
-- @Description: 装备狂欢特惠 cell
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyCell")
local EquipUpgradeBuyCell = class("EquipUpgradeBuyCell", superClass)

function EquipUpgradeBuyCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

return EquipUpgradeBuyCell