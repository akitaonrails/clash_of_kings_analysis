-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 龙魂狂欢特惠 cell
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyCell")
local DragonCarnivalBuyCell = class("DragonCarnivalBuyCell", superClass)

function DragonCarnivalBuyCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.DragonCarnivalBuy.DragonCarnivalBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

return DragonCarnivalBuyCell