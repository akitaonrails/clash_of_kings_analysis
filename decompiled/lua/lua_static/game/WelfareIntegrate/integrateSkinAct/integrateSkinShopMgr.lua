-- @Author: tangwen
-- @Desc:   皮肤活动商城管理类
-- @Note:   None
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr")
local integrateSkinShopMgr = class("integrateSkinShopMgr",superClass)

local _instance = nil
function integrateSkinShopMgr.getInstance()
    if _instance == nil then
        _instance = integrateSkinShopMgr.new("112")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateSkinShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002598"
end

function integrateSkinShopMgr:getCurrenceCount(  )
    local infoData = self:getLastInfoRespData()
    local td = infoData and infoData.goodsArray and infoData.goodsArray[1]
    if not td then
        return 0
    end

    local currCp = utils.getExtendClass("currencyComponent"):create(nil,tostring(td.currType),td.currId)
    return currCp:getNum()
end

function integrateSkinShopMgr:getCurrenceIcon(  )
    local infoData = self:getLastInfoRespData()
    local td = infoData and infoData.goodsArray and infoData.goodsArray[1]
    if not td then
        return "worldBossMail.png"
    end

    local currCp = utils.getExtendClass("currencyComponent"):create(nil,tostring(td.currType),td.currId)
    return currCp:getIcon()
end


return integrateSkinShopMgr