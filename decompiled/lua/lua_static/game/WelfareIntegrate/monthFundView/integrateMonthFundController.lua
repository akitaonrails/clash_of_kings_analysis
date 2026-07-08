local integrateMonthFundController = class("integrateMonthFundController")
integrateMonthFundController.__index = integrateMonthFundController
local MonthFundController = require("game.CommonPopup.MonthFundView.MonthFundController").getInstance()
function integrateMonthFundController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateMonthFundController:checkOpen()
	--检查有没有激活一个基金
    if not CCCommonUtilsForLua:isFunOpenByKey("month_fund") then
        return false
    end
  
    if not MonthFundController.isInit then
        dump("MonthFundController.isInit1+++")
        MonthFundController.isInit = true
        MonthFundController:pullAllMonthFunRewardData( )
    end
    return MonthFundController.isMonthFundOpen
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateMonthFundController:getTipsCount()
    if not CCCommonUtilsForLua:isFunOpenByKey("month_fund") then
        return 0
    end
    if not MonthFundController.isInit then
        dump("MonthFundController.isInit2+++")
        MonthFundController.isInit = true
        MonthFundController:pullAllMonthFunRewardData( )
    end
    return MonthFundController.monthFundRedPtCount
end

-- 必须实现的函数，创建对应页面
function integrateMonthFundController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.monthFundView.integrateMonthFundView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateMonthFundController:getObjName()
    return getLang("9441868")
end

-- 必须实现的函数
function integrateMonthFundController:getObjIcon()
    local pic = "yuejijin_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateMonthFundController

