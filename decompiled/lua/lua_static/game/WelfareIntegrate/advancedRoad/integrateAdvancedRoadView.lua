--[[ 
    进阶之路界面
    2019.2.26   Awen
 ]]
local integrateAdvancedRoadView = class("integrateAdvancedRoadView", 
	function()
        return cc.Layer:create()
	end)
integrateAdvancedRoadView.__index =  integrateAdvancedRoadView

function integrateAdvancedRoadView:create(viewSize, controller)
 local view = integrateAdvancedRoadView.new()
    Drequire("game.WelfareIntegrate.advancedRoad.integrateAdvancedRoadView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize, controller) then
        return view
    end
    return false
end

function integrateAdvancedRoadView:initView(viewSize, controller)
	Dprint("integrateAdvancedRoadView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "kingRoad_face")
    self.v_controller = require("game.WelfareIntegrate.advancedRoad.advancedRoadController").getInstance()
    self:setEndTime()
    return true
end

function integrateAdvancedRoadView:onEnter()
    registerScriptObserver(self, self.update, "integrateAdvancedRoadView:update")
    registerScriptObserver(self,self.changeTaskState,"msg.commonTaskView.finish")
    self.v_controller:reqData()
end

function integrateAdvancedRoadView:onExit()
    unregisterScriptObserver(self, "integrateAdvancedRoadView:update")
    unregisterScriptObserver(self, "msg.commonTaskView.finish")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function integrateAdvancedRoadView:onTouchBegan(x, y)
    return true
end

function integrateAdvancedRoadView:onTouchMoved(x, y)
end

function integrateAdvancedRoadView:onTouchEnded(x, y)

end

--活动结束时间
function integrateAdvancedRoadView:setEndTime()
    -- 剩余时间
    self.v_stamp = self.v_controller:getEndTime()/1000
    if self.v_stamp > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end

end

-- 更新界面
function integrateAdvancedRoadView:update()
    self.m_data = {}
    local taskArr = self.v_controller:getData()
    self.m_data.commandName = "openservertask.up_way_finish_task"
    self.m_data.taskArr = taskArr
    self.m_data.taskXMLName = "open_server_task"
    self.m_data.taskThemeName = "open_server_theme"
    local nodeSize = self.ui.m_nodeTask:getContentSize()

    self.layer = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView"):create(nodeSize,self.m_data,1)
    if self.layer then
        self.ui.m_nodeTask:removeChildByTag(25)    
        self.ui.m_nodeTask:addChild(self.layer)
        self.layer:setTag(25)
    end
  

end

-- 更新剩余时间
function integrateAdvancedRoadView:updateStamp(  )
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_stamp - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("182078", format_time(_time)))	--182078=剩余时间:{0}
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function integrateAdvancedRoadView:changeTaskState(dict)
    if self.layer then
        local tipsNum = self.layer:getTotalTipsNum()
        self.v_controller.tipsCount = tipsNum
        local _dict = CCDictionary:create()
		_dict:setObject(CCString:create("integrateAdvancedRoad"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, _dict)
    end
end

return integrateAdvancedRoadView