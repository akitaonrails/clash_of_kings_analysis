integrateDailyActiveController2025 = class("integrateDailyActiveController2025")

local instance = nil
function integrateDailyActiveController2025.getInstance()
    if not instance then 
        instance = integrateDailyActiveController2025.new() 
    end
    return instance
end

function integrateDailyActiveController2025:ctor()
    instance = self
end

function integrateDailyActiveController2025:purge()
    instance = nil
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateDailyActiveController2025:checkOpen ()
    local _controller = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.m_hasInit) then
        _controller:reqData()
        _controller.m_hasInit = true
    end
    return _isOpen
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateDailyActiveController2025:getTipsCount ()
    local _controller = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateDailyActiveController2025:createView (viewSize)
    local _controller = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
    if not _controller:isOpen() then
        return
    end
    local view = Drequire("game.NewDailyActive2025.NewDailyActiveView2025"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateDailyActiveController2025:getObjName ()
    return getLang("167543")
end

-- 必须实现的函数
function integrateDailyActiveController2025:getObjIcon ()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "DailyActiveReward.png"
	local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateDailyActiveController2025

