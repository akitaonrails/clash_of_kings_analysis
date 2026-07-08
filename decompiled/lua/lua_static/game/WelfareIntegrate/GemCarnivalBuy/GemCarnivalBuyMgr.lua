-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 宝石狂欢特惠 信息管理类

local superClass = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr")
local GemCarnivalBuyMgr = class("GemCarnivalBuyMgr", superClass)

local _instance = nil
function GemCarnivalBuyMgr.getInstance()
    if not _instance then 
        _instance = GemCarnivalBuyMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GemCarnivalBuyMgr:getActId(  )
    return "57618"
end

function GemCarnivalBuyMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('gem_carnival_preference')
end

function GemCarnivalBuyMgr:getActMakeKey()
    return 'GemCarnivalBuyClickedMarkTime'
end

function GemCarnivalBuyMgr:getControlKey()
    return 'integrateGemCarnivalBuy'
end

return GemCarnivalBuyMgr