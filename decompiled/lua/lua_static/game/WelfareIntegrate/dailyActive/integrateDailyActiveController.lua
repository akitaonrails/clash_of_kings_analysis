
integrateDailyActiveController = class("integrateDailyActiveController")
integrateDailyActiveController.__index = integrateDailyActiveController


function integrateDailyActiveController:ctor()
    _integrateDailyActiveController = self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateDailyActiveController:checkOpen ()
    -- dump('integrateDailyActiveController:checkOpen')
    if not CCCommonUtilsForLua:isFunOpenByKey("integrateDailyActive") then
        return false
    end
    return true
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDailyActiveController:getTipsCount ()
    -- 获取 日常任务奖励 和 周常任务奖励 的数量
    local count = 0
    local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
    if boxInfo then
        for k, info in pairs(boxInfo) do
            if info then
                local state = info:getProperty("state")
                if state == BOX_COMPLETE then
                    count = count + 1
                end
            end
        end
    end
    local weeklyBoxInfo = DailyActiveController:call("shared"):call("m_weeklyBoxInfo")
    if weeklyBoxInfo then
        for k, info in pairs(weeklyBoxInfo) do
            if info then
                local state = info:getProperty("state")
                if state == BOX_COMPLETE then
                    count = count + 1
                end
            end
        end
    end
    return count
end

-- 必须实现的函数，创建对应页面
function integrateDailyActiveController:createView (viewSize)
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch") then
        local view = Drequire("game.NewDailyActive.NewDailyActiveView"):create(viewSize)
        return view
    else
        local view = Drequire("game.WelfareIntegrate.dailyActive.integrateDailyActiveView"):create(viewSize)
        return view
    end
end

-- 必须实现的函数
function integrateDailyActiveController:getObjName ()
    return getLang("167543")
end

-- 必须实现的函数
function integrateDailyActiveController:getObjIcon ()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "DailyActiveReward.png"
	local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateDailyActiveController

