-- 通用红点推送
local CommonRedTipsController = class("CommonRedTipsController")
local _instance = nil
function CommonRedTipsController.getInstance()
    if _instance == nil then
        _instance = CommonRedTipsController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function CommonRedTipsController:ctor()
end

function CommonRedTipsController:purge()
end

local HandleSystemTbl = {
    [RedTipsModuleTypeEnum.DRAGON_STORE_MALL] = function(data)
        local shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
        shopMgr:getRedCommod():onPushShopRedMsg(data)
    end,
}

function CommonRedTipsController:onPushEvent(eventID, data)
	if HandleSystemTbl[eventID] then
		HandleSystemTbl[eventID](data)
	end
end

function CommonRedTipsController:handlePushedMsg(data)
    local tips = data.tips
    self:onPushEvent(atoi(data.moduleType),tips)
end

return CommonRedTipsController