-- @Author: tangwen
-- @Desc:   直到没有任何弹出界面才调用回调函数组件
-- @Note:   None

local callFuncWhenNoView = class("callFuncWhenNoView")
utils.callFuncWhenNoView = callFuncWhenNoView

function callFuncWhenNoView:ctor( call_back,parentIns )
    parentIns = parentIns or cc.Director:sharedDirector():getRunningScene()
    self.m_parentIns = parentIns
    self.m_call_back = call_back

    local condFunc = self:getCondFuc()
    condFunc:startCall(function (  )
        
        condFunc:removeFromParent(true)

        if call_back then
            call_back()
        end

        return true
    end)
end

function callFuncWhenNoView:getCondFuc(  )
    local condFunc = self.m_condFunc__
    if not condFunc then
        condFunc = utils.getExtendClass("conditionFunc"):create({false})
        self.m_parentIns:addChild(condFunc)
        self.m_condFunc__ = condFunc
        local popupController = PopupViewController:call("getInstance")
        condFunc.isAllConditionOk = function ( condSelf )
            local ct = tonumber(popupController:call("getCurrViewCount"))
            return ct == 0
        end
    end
    return condFunc
end

return callFuncWhenNoView