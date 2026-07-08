--[[ 
    日常奖励：荣耀之路控制类
    2019.5.16   Awen
 ]]
local integrateHonorRoadController = class("integrateHonorRoadController")
integrateHonorRoadController.__index = integrateHonorRoadController

function integrateHonorRoadController:ctor()
    return self
end

function integrateHonorRoadController:getViewKey()
    return "integrateHonorRoad"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateHonorRoadController:checkOpen()
    local _controller = require("game.activity.HonorRoad.HonorRoadController"):getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.isInit) then 
        _controller:reqData()
        _controller.isInit = true
    end
    return _isOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateHonorRoadController:getTipsCount()
    local _controller = require("game.activity.HonorRoad.HonorRoadController"):getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateHonorRoadController:createView(viewSize)
    local view = Drequire("game.activity.HonorRoad.HonorRoadMainLayer"):create(cc.size(viewSize.width, viewSize.height + 80))
    return view
end

-- 必须实现的函数
function integrateHonorRoadController:getObjName()
    return getLang("571019")  --571019=荣耀之路
end

-- 必须实现的函数
function integrateHonorRoadController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    local pic = "Ativity_iconLogo_12.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateHonorRoadController

