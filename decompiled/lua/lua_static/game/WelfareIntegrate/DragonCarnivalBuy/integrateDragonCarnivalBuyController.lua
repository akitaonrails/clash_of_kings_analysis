-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 龙魂狂欢特惠 整合类

local _mgrIns = require("game.WelfareIntegrate.DragonCarnivalBuy.DragonCarnivalBuyMgr").getInstance()
local integrateDragonCarnivalBuyController = class("integrateDragonCarnivalBuyController")
integrateDragonCarnivalBuyController.__index = integrateDragonCarnivalBuyController

local _instance = nil
function integrateDragonCarnivalBuyController.getInstance()
    if not _instance then 
        _instance = integrateDragonCarnivalBuyController.new() 
    end
    return _instance
end

function integrateDragonCarnivalBuyController:getViewKey()
    return "integrateDragonCarnivalBuy"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateDragonCarnivalBuyController:checkOpen()
    return _mgrIns:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateDragonCarnivalBuyController:getTipsCount()
    return _mgrIns:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateDragonCarnivalBuyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.DragonCarnivalBuy.DragonCarnivalBuyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDragonCarnivalBuyController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _mgrIns:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        -- 52122134=龙魂狂欢特惠
        nameStr = "52122134"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateDragonCarnivalBuyController:getObjIcon()
    local pic = "FormationBuy_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

return integrateDragonCarnivalBuyController

