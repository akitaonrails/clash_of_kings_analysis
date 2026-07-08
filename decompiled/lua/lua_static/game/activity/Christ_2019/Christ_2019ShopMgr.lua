local superClass = require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr")
-- require("game.shop.ShopMallController")
local Christ_2019ShopMgr = class("Christ_2019ShopMgr",superClass)
--[[
]]

local _instance = nil
function Christ_2019ShopMgr.getInstance()
    if _instance == nil then
      --dump("Christ_2019ShopMgr create one")
        _instance = Christ_2019ShopMgr.new("108")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function Christ_2019ShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002523"
end

return Christ_2019ShopMgr