local integrateGrowthFundController = class("integrateGrowthFundController")
integrateGrowthFundController.__index = integrateGrowthFundController

function integrateGrowthFundController:ctor()
	return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateGrowthFundController:checkOpen()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then --跨服状态
        return false
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("growth_fund_1") 
        or not CCCommonUtilsForLua:isFunOpenByKey("integrate_growthFun_NewbeeCastle") then
        return false
    end
    
    local show,reason = GrowthFundController:checkEnableState()
    return show
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateGrowthFundController:getTipsCount(  )
    -- dump(GrowthFundController.m_data,"integrateGrowthFundController:getTipsCount+++")
    local buyFlag = GrowthFundController:getIsBuy()
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local lastClickTime = CCUserDefault:sharedUserDefault():getIntegerForKey("GrowthFundClickTimeStamp" .. uid, 0)
    local isToday = ActivityController:call("checkIsToday", lastClickTime)
    if (false == buyFlag) and (not isToday) then
        return 1
    else
        return 0
    end
end

-- 必须实现的函数，创建对应页面
function integrateGrowthFundController:createView(viewSize)
    --记录显示页面的时间
    local now = GlobalData:call("getTimeStamp")
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    cc.UserDefault:getInstance():setIntegerForKey("GrowthFundClickTimeStamp" .. uid, now)
    cc.UserDefault:getInstance():flush()

    local view = Drequire("game.WelfareIntegrate.integrateGrowthFund.integrateGrowthFundView"):create(viewSize) -- viewSize
    return view
end

-- 必须实现的函数
function integrateGrowthFundController:getObjName()
    local tblTips = GrowthFundController:getTblCurTitleTips()
    if tblTips then 
        return tblTips.title
    end
    return getLang("9401186")
end

-- 必须实现的函数
function integrateGrowthFundController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "chengzhangjijin.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateGrowthFundController

