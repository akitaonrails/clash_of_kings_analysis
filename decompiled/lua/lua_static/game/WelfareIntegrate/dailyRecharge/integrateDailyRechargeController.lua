local integrateDailyRechargeController = class("integrateDailyRechargeController")
integrateDailyRechargeController.__index = integrateDailyRechargeController
local DailyRechargeController = require("game.WelfareIntegrate.dailyRecharge.DailyRechargeController").getInstance()

function integrateDailyRechargeController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateDailyRechargeController:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("daily_recharge") then
        if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") then
            return DailyRechargeController:isOpen()
        end
        return true and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
    end
    return false
end

function integrateDailyRechargeController:checkOpenForKPICenter()
    if CCCommonUtilsForLua:isFunOpenByKey("daily_recharge") then
        if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") then
            return DailyRechargeController:checkOpenForKPICenter()
        end
        return true
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDailyRechargeController:getTipsCount()
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") and DailyRechargeController:getExchangeData() then
        local isGetFreeRewarded = DailyRechargeController:getIsFreeRewarded()
        return isGetFreeRewarded and isGetFreeRewarded == "0" and 1 or 0
    end

    local lastShowTime = cc.UserDefault:getInstance():getIntegerForKey("IntegrateDailyRechargeClickedTime", 0)
    local nowTime = getWorldTime()
    -- local intervalTime = 60
    local intervalTime = 24*60*60
    if lastShowTime == 0 or (nowTime - lastShowTime) > intervalTime then 
        WelfareIntegrateMainController.isIntegrateDailyRechargeClicked = false
    else
        if WelfareIntegrateMainController.isIntegrateDailyRechargeClicked == nil then 
            WelfareIntegrateMainController.isIntegrateDailyRechargeClicked = true
        end
    end
    return WelfareIntegrateMainController.isIntegrateDailyRechargeClicked and 0 or 1
end

function integrateDailyRechargeController:getRedDotCount()
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") then
        if DailyRechargeController:getExchangeData()  then
            local isGetFreeRewarded = DailyRechargeController:getIsFreeRewarded()
            return isGetFreeRewarded and isGetFreeRewarded == "0" and 1 or 0
        else
            DailyRechargeController:reqData()
            return 0
        end
    end

    return 0
end

function integrateDailyRechargeController:postRedCount()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):addDot(self:getActId(),true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):removeDot(self:getActId())
    end
end

function integrateDailyRechargeController:getActId()
    return "exchangeID1"
end

-- 必须实现的函数，创建对应页面
function integrateDailyRechargeController:createView(viewSize)
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") and DailyRechargeController:isCanCreateView() then
        local view = Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeView_V2"):create(viewSize, DailyRechargeController)
        return view
    end
    local view = Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDailyRechargeController:getObjName()
    return getLang("9200217")   --9200217=每日好礼
end

-- 必须实现的函数
function integrateDailyRechargeController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "DailyRechargeSmall2.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateDailyRechargeController

