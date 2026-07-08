-- @Author:fenghaibin 
-- @Date: 2020-03-27
-- @Description: 每日礼包组整合类

local _mgrIns = require("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenMgr").getInstance()
local integrateDailyRechargeGreenController = class("integrateDailyRechargeGreenController")
integrateDailyRechargeGreenController.__index = integrateDailyRechargeGreenController
_integrateDailyRechargeGreenController = nil

function integrateDailyRechargeGreenController.getInstance()
    if not _integrateDailyRechargeGreenController then 
        _integrateDailyRechargeGreenController = integrateDailyRechargeGreenController.new() 
    end
    return _integrateDailyRechargeGreenController
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateDailyRechargeGreenController:checkOpen()
    return _mgrIns:isOpen()
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDailyRechargeGreenController:getTipsCount()
    local isGetFreeRewarded = _mgrIns and _mgrIns.getIsFreeRewarded and _mgrIns:getIsFreeRewarded()
    return isGetFreeRewarded and isGetFreeRewarded == "0" and 1 or 0
end

-- 必须实现的函数，创建对应页面
function integrateDailyRechargeGreenController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDailyRechargeGreenController:getObjName()
    return getLang("9200217")   --9200217=每日好礼
end

-- 必须实现的函数
function integrateDailyRechargeGreenController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "DailyRechargeSmall2.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateDailyRechargeGreenController

