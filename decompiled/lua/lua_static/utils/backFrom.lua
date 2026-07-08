-- @Author: tangwen
-- @Desc:   None
-- @Note:   None

local backFrom = class("backFrom")
utils.backFrom = backFrom

local Back_Handler = {}

function backFrom:ctor( node,viewName )
    self.m_node = node
    self.m_viewName = viewName

    local old_fun = node.onCleanup
    if old_fun then
        local new_fun = function ( nodeIns, ... )
            old_fun(nodeIns, ...)
            self:onBackCalled(node)
        end
        node.onCleanup = new_fun
    else
        local function onNodeEvent( event )
            if event == "cleanup" then
                self:onBackCalled(node)
            end
        end
        node:registerScriptHandler(onNodeEvent)
    end

end

function backFrom:setFrom( from_name )
    self.m_from_name = from_name
end

function backFrom:unsetFrom(  )
    self.m_from_name = nil
end

function backFrom:onBackCalled( node )
    if self.m_had_called__ then
        return
    end
    self.m_had_called__ = true

    if self.m_viewName then
        require('game.controller.BackFromMgr').getInstance():recordView(false,self.m_viewName)
        unregisterScriptObserver(node,"guide_index_change")
    end

    if not node.__close_by_btn__ then
        return
    end

    local hd = Back_Handler[self.m_from_name]
    if hd then
        local entryId
        entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)

            PopupViewController:call("removeAllPopupView")
            hd()
        end, 0.1, false)
    end
end

Back_Handler['back2_kpi_center1'] = function (  )
    local lua_path = "game.activity.ActivityPage.ActivityPageView"
    local view = Drequire(lua_path):create(nil,1)
    PopupViewController:addPopupView(view)
end

Back_Handler['back2_kpi_center2'] = function (  )
    local lua_path = "game.activity.ActivityPage.ActivityPageView2"
    local view = Drequire(lua_path):create(nil,2)
    PopupViewController:addPopupView(view)
end


return backFrom