-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 宝石狂欢特惠 cell
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyCell")
local GemCarnivalBuyCell = class("GemCarnivalBuyCell", superClass)

function GemCarnivalBuyCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

return GemCarnivalBuyCell