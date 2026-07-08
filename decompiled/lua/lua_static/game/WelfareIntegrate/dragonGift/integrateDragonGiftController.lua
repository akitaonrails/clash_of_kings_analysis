local integrateDragonGiftController = class("integrateDragonGiftController")
integrateDragonGiftController.__index = integrateDragonGiftController

local integrateDragonGiftInstance= nil

function integrateDragonGiftController.getInstance()
	if integrateDragonGiftInstance == nil then
		integrateDragonGiftInstance = integrateDragonGiftController.new()
	end
	return integrateDragonGiftInstance
end


function integrateDragonGiftController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启日常活动
function integrateDragonGiftController:checkOpen()
    -- cclog("integrateDragonGiftController:checkOpen() %s",CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward"))
    if CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward") and CCCommonUtilsForLua:isFunOpenByKey("dragonGift_daily") then--日常活动开关
        local dataController = UserRewardController
        if dataController and dataController.m_data and sizen(dataController.m_data) > 0 then
            return true
        end
    end
    return false
end
--判断kpi活动中是否开启
function integrateDragonGiftController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward") and CCCommonUtilsForLua:isFunOpenByKey("dragonGift_kpi") then--kpi活动开关
        return true
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDragonGiftController:getTipsCount()
    -- dump("integrateDragonGiftController:getTipsCount")
    local dataController = UserRewardController
    if dataController and dataController.m_data then 
    	local curDay = dataController.m_data.curDay

        local tipCount = dataController:getTipCount(curDay)
        if tipCount > 0 then
            return tipCount
        end
    end

    if dataController:isBlueDragonOpen() then
        if dataController:hasFirstShowFlag() then
            return 1
        end
    end
    
    if dataController:hasNewFlag() then
        CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
        return "icon_huodong_new.png|up_down"
    end
    return 0
end

function integrateDragonGiftController:getRedDotCount()
    local dataController = UserRewardController
    if dataController then
        if dataController.m_data then
            local curDay = dataController.m_data.curDay

            local tipCount = dataController:getTipCount(curDay)
            if tipCount > 0 then
                return tipCount
            end
        else
            dataController:getDataInfo()
        end
    end

    return 0
end

function integrateDragonGiftController:postRedCount()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):addDot(self:getActId(),true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):removeDot(self:getActId())
    end
end

function integrateDragonGiftController:getActId()
    return "9012595"
end

-- 必须实现的函数，创建对应页面
function integrateDragonGiftController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.dragonGift.integrateDragonGiftView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDragonGiftController:getObjName()
    return GlobalDataCtr.checkIsGreenServer() and getLang("9800400") or getLang("9401203")
end

-- 必须实现的函数
function integrateDragonGiftController:getObjIcon()
    local spr
    if GlobalDataCtr.checkIsGreenServer() then
        CCLoadSprite:call("loadDynamicResourceByName", "DragonGiftGreen_face")
        local pic = "daily_dragon_green.png"
        local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
        if isDef then
            spr:setPosition(-5, 0)
        end
    else
        CCLoadSprite:call("doResourceByCommonIndex", 7, true)
        local pic = "daily_dragon.png"
        local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
        if not isDef then
            spr:setScale(0.7)
        end
    end

    -- local dataController = UserRewardController
    -- if dataController:isBlueDragonOpen() then

    -- end

    return spr
end

return integrateDragonGiftController

