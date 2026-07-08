local integrateGodGiftController = class("integrateGodGiftController")

function integrateGodGiftController:ctor()
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateGodGiftController:checkOpen()
    if isCrossServerNow() then return false end
    if CCCommonUtilsForLua:isFunOpenByKey("god_blessing") then
        if DynamicResourceController2:call("checkDynamicResource", "godGift_face") then
            return self.ctrl.isShow
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateGodGiftController:getTipsCount()
    local count = 0
    if self.ctrl:isChooseState() then
        count = 1
    elseif self.ctrl:isSignState() then
        if self.ctrl.isSign == false then
            count = 1
        end
    elseif self.ctrl:isPrayState() then
        count = self.ctrl.canWish
    elseif self.ctrl:isRewardState() then
        count = 1
    end
    return count
end

-- 必须实现的函数，创建对应页面
function integrateGodGiftController:createView(viewSize)
    return Drequire("game.WelfareIntegrate.godGift.GodGiftMainView"):create(viewSize)
end

-- 必须实现的函数
function integrateGodGiftController:getObjName()
    return getLang("681001")
end

-- 必须实现的函数
function integrateGodGiftController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "godGift_face")
    local pic = "godGiftIcon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end
function integrateGodGiftController:getViewKey()
 return "integrateGodGift"
end
return integrateGodGiftController

