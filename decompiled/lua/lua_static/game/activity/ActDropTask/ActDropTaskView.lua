-- 周年庆掉落任务新兵种
local ActDropTaskView = class("ActDropTaskView", cc.Node)

function ActDropTaskView:create(id, viewSize) 
    local view = ActDropTaskView.new()
    Drequire("game.activity.ActDropTask.ActDropTaskView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function ActDropTaskView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NADrop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")

    self.ctrl = require("game.activity.ActDropTask.ActDropTaskController").getInstance()
    self.m_id =  self.ctrl.activityId
    local actObj = ActivityController:call("getActObj", tostring(id))
	if not actObj then
		return false
	end
    self.m_isInit = true
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000
   
    return true
end

function ActDropTaskView:refreshView()
    self.m_data = self.ctrl:getInfo()
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000
    self.m_itemId = self.m_data.itemId
    if atoi(self.m_itemId) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 108, true)
        self.ui.m_iconNode:addChild(icon)
    end

    local data = self.ctrl:getShowData()
    local offest = self.ui.m_contentTable:getContentOffset()
    self.ui:setTableViewDataSource("m_contentTable", data)
    if not self.m_isInit then
        self.ui.m_contentTable:setContentOffset(cc.p(offest.x,offest.y))
    end
    self.m_isInit = true
end

function ActDropTaskView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function ActDropTaskView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        
        self.ui.m_labelStamp:setString(getLang("41576279",format_time(_time)))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function ActDropTaskView:onClickTip()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(self.ctrl:getActDesc(),{title = getLang("53119880")})
    PopupViewController:addPopupView(view)
end

function ActDropTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, 'MSG_ANNIDROPTASKNA_DATA')
     self.ctrl:reqData()
    self:refreshView()
    self:updateActityTime()
    self.ctrl:saveRedPoint()
end

function ActDropTaskView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self, "MSG_ANNIDROPTASKNA_DATA")
end

return ActDropTaskView 