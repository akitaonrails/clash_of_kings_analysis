local integrateSpeGiftPackController = class("integrateSpeGiftPackController")
integrateSpeGiftPackController.__index = integrateSpeGiftPackController

function integrateSpeGiftPackController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateSpeGiftPackController:checkOpen()
    return true
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateSpeGiftPackController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateSpeGiftPackController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.specialGiftPackage.integrateSpeGiftPackView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateSpeGiftPackController:getObjName()
    return getLang("9000023")
end

-- 必须实现的函数
function integrateSpeGiftPackController:getObjIcon()
    local pic = "7dayIcon.png"
    local tPic,isdef = utils.getSafeSprite(pic,"Ativity_iconLogo_12.png")
    return tPic
end

return integrateSpeGiftPackController

