--[[ 
    首充礼包控制类
    2019.7.17   Awen
 ]]
local integrateFirstChargeController = class("integrateFirstChargeController")
integrateFirstChargeController.__index = integrateFirstChargeController

function integrateFirstChargeController:ctor()
    return self
end

function integrateFirstChargeController:getViewKey()
    return "integrateFirstCharge"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateFirstChargeController:checkOpen()
    local _controller = require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance()
    return _controller:isOpen() and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
end

function integrateFirstChargeController:checkOpenForKPICenter()
    local _controller = require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateFirstChargeController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateFirstChargeController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.firstCharge.integrateFirstChargeView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateFirstChargeController:getObjName()
    return getLang("660074")  --660074=首充好礼
end

-- 必须实现的函数
function integrateFirstChargeController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    local pic = "icon_first_charge.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateFirstChargeController

