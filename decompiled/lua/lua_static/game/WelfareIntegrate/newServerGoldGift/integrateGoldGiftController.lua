--新服金币礼包 fhb 20190926

local integrateGoldGiftController = class("integrateGoldGiftController")
integrateGoldGiftController.__index = integrateGoldGiftController
 _instanceIntegrateGoldGiftController = nil


function integrateGoldGiftController:ctor()
    return self
end

function integrateGoldGiftController.getInstance()
    if not _instanceIntegrateGoldGiftController then 
        _instanceIntegrateGoldGiftController = integrateGoldGiftController.new() 
    end
    return _instanceIntegrateGoldGiftController
end

function integrateGoldGiftController:getViewKey()
    return "integrateGoldGift"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateGoldGiftController:checkOpen()
    local _controller = require("game.WelfareIntegrate.newServerGoldGift.GoldGiftController").getInstance()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateGoldGiftController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateGoldGiftController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateGoldGiftController:getObjName()
    return getLang("350356")
end

-- 必须实现的函数
function integrateGoldGiftController:getObjIcon()
    --CCLoadSprite:call("loadDynamicResourceByName", "newServerGoldGift_face")
    local pic = "ns_gift_tubiao.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end

return integrateGoldGiftController

