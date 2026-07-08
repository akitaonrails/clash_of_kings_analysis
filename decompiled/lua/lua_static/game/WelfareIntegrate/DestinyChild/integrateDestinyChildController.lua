-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子整合类

local _controller = require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance()
local integrateDestinyChildController = class("integrateDestinyChildController")
integrateDestinyChildController.__index = integrateDestinyChildController
 _instanceIntegrateDestinyChildController = nil

function integrateDestinyChildController:ctor()
    return self
end

function integrateDestinyChildController.getInstance()
    if not _instanceIntegrateDestinyChildController then 
        _instanceIntegrateDestinyChildController = integrateDestinyChildController.new() 
    end
    return _instanceIntegrateDestinyChildController
end

function integrateDestinyChildController:getViewKey()
    return "integrateDestinyChild"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateDestinyChildController:checkOpen()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateDestinyChildController:getTipsCount()
    return _controller:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateDestinyChildController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.DestinyChild.DestinyChildView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDestinyChildController:getObjName()
    return getLang("9800248")   -- 9800248=命运之子
end

-- 必须实现的函数
function integrateDestinyChildController:getObjIcon()
    local pic = "DestinyChild_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end

return integrateDestinyChildController

