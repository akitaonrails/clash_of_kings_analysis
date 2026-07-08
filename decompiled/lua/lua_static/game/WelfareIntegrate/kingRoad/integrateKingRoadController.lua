--[[ 
    王者之路控制类
    2019.2.26   Awen
 ]]
local integrateKingRoadController = class("integrateKingRoadController")
integrateKingRoadController.__index = integrateKingRoadController

function integrateKingRoadController:ctor()
    return self
end

function integrateKingRoadController:getViewKey()
    return "integrateKingRoad"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateKingRoadController:checkOpen()
    local _controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.isInit) then 
        _controller:reqData()
        _controller.isInit = true
    end
    return _isOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateKingRoadController:getTipsCount()
    local _controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateKingRoadController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.kingRoad.integrateKingRoadView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateKingRoadController:getObjName()
    return getLang("9700366")  --9700366=王者之路
end

-- 必须实现的函数
function integrateKingRoadController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    local pic = "icon_king_return.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateKingRoadController

