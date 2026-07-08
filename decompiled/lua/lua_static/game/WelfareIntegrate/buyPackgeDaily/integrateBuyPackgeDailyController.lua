-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金整合类

local integrateBuyPackgeDailyController = class("integrateBuyPackgeDailyController")
integrateBuyPackgeDailyController.__index = integrateBuyPackgeDailyController
 _instanceIntegrateBuyPackgeDailyController = nil


function integrateBuyPackgeDailyController:ctor()
    return self
end

function integrateBuyPackgeDailyController.getInstance()
    if not _instanceIntegrateBuyPackgeDailyController then 
        _instanceIntegrateBuyPackgeDailyController = integrateBuyPackgeDailyController.new() 
    end
    return _instanceIntegrateBuyPackgeDailyController
end

function integrateBuyPackgeDailyController:getViewKey()
    return "integrateBuyPackgeDaily"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateBuyPackgeDailyController:checkOpen()
    local _controller = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance("57486")
    return _controller:isOpen("57486") and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
end

function integrateBuyPackgeDailyController:checkOpenForKPICenter()
    local _controller = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance("57486")
    return _controller:isOpen("57486")
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateBuyPackgeDailyController:getTipsCount()
    -- return 0
    local _controller = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance("57486")
    return _controller:isCanGetFreeRwd() and 1 or 0
end

-- 必须实现的函数，创建对应页面
function integrateBuyPackgeDailyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyNew.BuyPackgeDailyNewView"):create(viewSize, "57486")
    return view
end

-- 必须实现的函数
function integrateBuyPackgeDailyController:getObjName()
    return getLang("9461260")
end

-- 必须实现的函数
function integrateBuyPackgeDailyController:getObjIcon()
    local pic = "BuyPackgeDaily_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if isDef then
        spr:setScale(0.9)
        spr:setPosition(-5, 0)
    end
    return spr
end

return integrateBuyPackgeDailyController

