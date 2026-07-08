local superClass = require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr")
-- require("game.shop.ShopMallController")
local Double12_2019ShopMgr = class("Double12_2019ShopMgr",superClass)
--[[
]]

local _instance = nil
function Double12_2019ShopMgr.getInstance()
    if _instance == nil then
      --dump("Double12_2019ShopMgr create one")
        _instance = Double12_2019ShopMgr.new("108")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function Double12_2019ShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "350449"
end

return Double12_2019ShopMgr