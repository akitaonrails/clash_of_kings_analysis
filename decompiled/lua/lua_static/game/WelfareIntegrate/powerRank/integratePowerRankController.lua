--[[ 
    傲视群雄-新服战力排行榜活动
    2019.8.8   Awen
 ]]
local integratePowerRankController = class("integratePowerRankController")
integratePowerRankController.__index = integratePowerRankController

function integratePowerRankController:ctor()
    return self
end

function integratePowerRankController:getViewKey()
    return "integratePowerRank"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integratePowerRankController:checkOpen()
    local _controller = require("game.WelfareIntegrate.powerRank.PowerRankController").getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.isInit) then 
        _controller:reqTaskData()
        _controller.isInit = true
    end
    return _isOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integratePowerRankController:getTipsCount()
    local _controller = require("game.WelfareIntegrate.powerRank.PowerRankController").getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integratePowerRankController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.powerRank.integratePowerRankView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integratePowerRankController:getObjName()
    return getLang("663511")  --663511=傲视群雄
end

-- 必须实现的函数
function integratePowerRankController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "PowerSort_face")
    local pic = "powersort_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integratePowerRankController

