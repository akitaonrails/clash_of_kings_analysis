-- @Author:fenghaibin 
-- @Date: 2021-04-16
-- @Description: 装备狂欢特惠 整合类

local _mgrIns = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr").getInstance()
local integrateEquipUpgradeBuyController = class("integrateEquipUpgradeBuyController")
integrateEquipUpgradeBuyController.__index = integrateEquipUpgradeBuyController

local _instance = nil
function integrateEquipUpgradeBuyController.getInstance()
    if not _instance then 
        _instance = integrateEquipUpgradeBuyController.new() 
    end
    return _instance
end

function integrateEquipUpgradeBuyController:getViewKey()
    return "integrateEquipUpgradeBuy"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateEquipUpgradeBuyController:checkOpen()
    return _mgrIns:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateEquipUpgradeBuyController:getTipsCount()
    return _mgrIns:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateEquipUpgradeBuyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateEquipUpgradeBuyController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _mgrIns:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        -- 52122129=装备狂欢特惠
        nameStr = "52122129"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateEquipUpgradeBuyController:getObjIcon()
    local pic = "FormationBuy_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

return integrateEquipUpgradeBuyController

