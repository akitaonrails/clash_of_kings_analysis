local integrateNewbornCastleController = class("integrateNewbornCastleController")
integrateNewbornCastleController.__index = integrateNewbornCastleController

function integrateNewbornCastleController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateNewbornCastleController:checkOpen()
    local _isEnable, _ = NewbeeCastleController:checkEnableState()
    Dprint('integrateNewbornCastleController:checkOpen', _isEnable, CCCommonUtilsForLua:isFunOpenByKey("integrate_growthFun_NewbeeCastle"))
    return _isEnable and CCCommonUtilsForLua:isFunOpenByKey("integrate_growthFun_NewbeeCastle")
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateNewbornCastleController:getTipsCount()
    if CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then
        return 0
    else
        local mainCityLv = FunBuildController:call("getMainCityLv")
        return math.max((mainCityLv - atoi(NewbeeCastleController.curLevel) + 1), 0)
    end
end

-- 必须实现的函数，创建对应页面
function integrateNewbornCastleController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleView"):create(viewSize) -- viewSize
    return view
end

-- 必须实现的函数
function integrateNewbornCastleController:getObjName()
    return getLang("180075")
end

-- 必须实现的函数
function integrateNewbornCastleController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "integrateNewbeeCastle.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr

end

return integrateNewbornCastleController