-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 龙魂狂欢特惠 信息管理类

local superClass = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr")
local DragonCarnivalBuyMgr = class("DragonCarnivalBuyMgr", superClass)

local _instance = nil
function DragonCarnivalBuyMgr.getInstance()
    if not _instance then 
        _instance = DragonCarnivalBuyMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DragonCarnivalBuyMgr:getActId(  )
    return "57617"
end

function DragonCarnivalBuyMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('dragon_treasure_carnival_preference')
end

function DragonCarnivalBuyMgr:getActMakeKey()
    return 'DragonCarnivalBuyClickedMarkTime'
end

function DragonCarnivalBuyMgr:getControlKey()
    return 'integrateDragonCarnivalBuy'
end

return DragonCarnivalBuyMgr