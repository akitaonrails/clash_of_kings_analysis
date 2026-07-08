
local integrateDragonBPController = class("integrateDragonBPController")

function integrateDragonBPController:ctor()
    self.ctrl = require("game.WelfareIntegrate.DragonBP.DragonBPController").getInstance()
   
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateDragonBPController:checkOpen()
   return self.ctrl:checkIsOpen()
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDragonBPController:getTipsCount()
    
    local count = self.ctrl:getTipsCount()
    return count
end

-- 必须实现的函数，创建对应页面
function integrateDragonBPController:createView(viewSize)
    return  Drequire("game.WelfareIntegrate.DragonBP.DragonBPView").create(viewSize)
end

-- 必须实现的函数
function integrateDragonBPController:getObjName()
    return getLang("52044976")
end

-- 必须实现的函数
function integrateDragonBPController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "57581_face")
    local pic = "integrateDragonBP.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end
function integrateDragonBPController:getViewKey()
   return "integrateDragonBP"
end
return integrateDragonBPController

