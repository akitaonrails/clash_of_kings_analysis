-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买整合类

local _controller = require("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyMgr").getInstance()
local integrateMustBuyDailyController = class("integrateMustBuyDailyController")
integrateMustBuyDailyController.__index = integrateMustBuyDailyController
 _instanceIntegrateMustBuyDailyController = nil

function integrateMustBuyDailyController:ctor()
    return self
end

function integrateMustBuyDailyController.getInstance()
    if not _instanceIntegrateMustBuyDailyController then 
        _instanceIntegrateMustBuyDailyController = integrateMustBuyDailyController.new() 
    end
    return _instanceIntegrateMustBuyDailyController
end

function integrateMustBuyDailyController:getViewKey()
    return "integrateMustBuyDaily"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateMustBuyDailyController:checkOpen()
    return _controller:isOpen() and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
end

function integrateMustBuyDailyController:checkOpenForKPICenter()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateMustBuyDailyController:getTipsCount()
    return _controller:getShowTips()
end

-- 必须实现的函数，创建对应页面
function integrateMustBuyDailyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateMustBuyDailyController:getObjName()
    return getLang("9800228")
end

-- 必须实现的函数
function integrateMustBuyDailyController:getObjIcon()
    local pic = "MustBuyDaily_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end

return integrateMustBuyDailyController

