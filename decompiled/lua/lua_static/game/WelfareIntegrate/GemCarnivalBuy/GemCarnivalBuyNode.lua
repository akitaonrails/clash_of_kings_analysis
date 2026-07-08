-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 宝石狂欢特惠 reward node
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyNode")
local GemCarnivalBuyNode = class("GemCarnivalBuyNode", superClass)

function GemCarnivalBuyNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

return GemCarnivalBuyNode