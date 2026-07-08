-- @Author:fenghaibin 
-- @Date: 2020-03-24
-- @Description: 登录有礼整合类

local _controller = require("game.WelfareIntegrate.SignInGift.SignInGiftMgr").getInstance()
local integrateSignInGiftController = class("integrateSignInGiftController")
integrateSignInGiftController.__index = integrateSignInGiftController
 _instanceIntegrateSignInGiftController = nil

function integrateSignInGiftController:ctor()
    return self
end

function integrateSignInGiftController.getInstance()
    if not _instanceIntegrateSignInGiftController then 
        _instanceIntegrateSignInGiftController = integrateSignInGiftController.new() 
    end
    return _instanceIntegrateSignInGiftController
end

function integrateSignInGiftController:getViewKey()
    return "integrateSignInGift"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateSignInGiftController:checkOpen()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateSignInGiftController:getTipsCount()
    return _controller:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateSignInGiftController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.SignInGift.SignInGiftView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateSignInGiftController:getObjName()
    return getLang("9461338")   -- 9461338=登录有礼
end

-- 必须实现的函数
function integrateSignInGiftController:getObjIcon()
    local pic = "SignInGift_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end

return integrateSignInGiftController

