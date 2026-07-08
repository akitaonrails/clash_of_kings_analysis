--[[ 
    进阶王者之路控制类
    2019.2.26   Awen
 ]]
local integrateAdvancedRoadController = class("integrateAdvancedRoadController")
integrateAdvancedRoadController.__index = integrateAdvancedRoadController

function integrateAdvancedRoadController:ctor()
    return self
end

function integrateAdvancedRoadController:getViewKey()
    return "integrateAdvancedRoad"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateAdvancedRoadController:checkOpen()
    local _controller = require("game.WelfareIntegrate.advancedRoad.advancedRoadController").getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.isInit) then 
        _controller:reqData()
        _controller.isInit = true
    end
    return _isOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateAdvancedRoadController:getTipsCount()
    local _controller = require("game.WelfareIntegrate.advancedRoad.advancedRoadController").getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateAdvancedRoadController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.advancedRoad.integrateAdvancedRoadView"):create(viewSize, self)
    return view
end

-- 必须实现的函数
function integrateAdvancedRoadController:getObjName()
    return getLang("9700367")  --9700367=进阶之路
end

-- 必须实现的函数
function integrateAdvancedRoadController:getObjIcon()
    local pic = "icon_king_return_role.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateAdvancedRoadController

