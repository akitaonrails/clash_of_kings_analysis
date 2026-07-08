--百万雄兵
local IntegrateMillionSoldiersController = class("IntegrateMillionSoldiersController")

function IntegrateMillionSoldiersController:ctor()
    self.ctrl = require("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersController").getInstance()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function IntegrateMillionSoldiersController:checkOpen()
    return self.ctrl:isOpen()
end 

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function IntegrateMillionSoldiersController:getTipsCount()
    
    return  self.ctrl:getRedCount()
end

-- 必须实现的函数，创建对应页面
function IntegrateMillionSoldiersController:createView(viewSize)
    return Drequire("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersView"):create(viewSize,"57566")
end

-- 必须实现的函数
function IntegrateMillionSoldiersController:getObjName()
    return getLang("52034101")
end

-- 必须实现的函数
function IntegrateMillionSoldiersController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "millionSoldiers_face")
    local pic = "millionSoldiers_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end
function IntegrateMillionSoldiersController:getViewKey()
 return "IntegrateMillionSoldiers"
end
return IntegrateMillionSoldiersController

