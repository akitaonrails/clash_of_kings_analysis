--[[ 
    作战任务控制类
    2019.8.12   Awen
 ]]
local integrateMergeServerController = class("integrateMergeServerController")
integrateMergeServerController.__index = integrateMergeServerController

function integrateMergeServerController:ctor()
    return self
end

function integrateMergeServerController:getViewKey()
    return "MergeServerActivity"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateMergeServerController:checkOpen()
    local _controller = require("game.activity.MergeServerActivity.MergeServerController").getInstance()
    local _isOpen = _controller:isOpen()
    if _isOpen and (not _controller.isInit) then 
        _controller:reqData()
        _controller.isInit = true
    end
    return _isOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateMergeServerController:getTipsCount()
    local _controller = require("game.activity.MergeServerActivity.MergeServerController").getInstance()
    if _controller:isOpen() then
        return _controller:getTipsCount()
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateMergeServerController:createView(viewSize)
    local view = Drequire("game.activity.MergeServerActivity.MergeServerPrepareTaskView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateMergeServerController:getObjName()
    return getLang("561001")  --作战任务
end

-- 必须实现的函数
function integrateMergeServerController:getObjIcon()
    local pic = "msa_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateMergeServerController

