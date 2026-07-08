-- @Author:fenghaibin 
-- @Date: 2020-12-01
-- @Description: 感恩有礼整合类

local _controller = require("game.WelfareIntegrate.ThankfulGift.ThankfulGiftMgr").getInstance()
local integrateThankfulGiftController = class("integrateThankfulGiftController")
integrateThankfulGiftController.__index = integrateThankfulGiftController
local _instance = nil

function integrateThankfulGiftController.getInstance()
    if not _instance then 
        _instance = integrateThankfulGiftController.new() 
    end
    return _instance
end

function integrateThankfulGiftController:getViewKey()
    return "integrateThankfulGift"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateThankfulGiftController:checkOpen()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateThankfulGiftController:getTipsCount()
    return _controller:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateThankfulGiftController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.ThankfulGift.ThankfulGiftView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateThankfulGiftController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _controller:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "50001000"    -- 感恩有礼
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateThankfulGiftController:getObjIcon()
    local pic = "ThankfulGift_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateThankfulGiftController

