local integrateNewbieTaskController = class("integrateNewbieTaskController")
integrateNewbieTaskController.__index = integrateNewbieTaskController

function integrateNewbieTaskController:ctor()
	return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
_requestNewbieTaskData = _requestNewbieTaskData or false
Drequire('game.newbieTask.NewbieTaskController')
function integrateNewbieTaskController:checkOpen()
    --【Awen】新服活动开启，关闭此活动 
    local _controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
    if _controller:isActivityOpen() then
        return false
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("integrate_NewbieTask") then
        return false
    end
    local ctl = NewbieTaskController.getInstance()
    if ctl.initialized then
        local eff = ctl:isEffective()
        return eff
    else
        if not _requestNewbieTaskData then
            ctl:requestData()
            _requestNewbieTaskData = true
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateNewbieTaskController:getTipsCount(  )
    local ctl = NewbieTaskController.getInstance()
    local count = 0
    if ctl.initialized and ctl:isEffective() then
        count = ctl:getRewardCount()
    end
    return count
end

-- 必须实现的函数，创建对应页面
function integrateNewbieTaskController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.integrateNewbieTask.integrateNewbieTaskView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateNewbieTaskController:getObjName()
    return _lang("176026")
end

-- 必须实现的函数
function integrateNewbieTaskController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "integrateGrowthFund1.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateNewbieTaskController

