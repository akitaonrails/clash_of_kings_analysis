-- 周年庆掉落任务
local AnniDropTaskView = class("AnniDropTaskView", cc.Node)

function AnniDropTaskView:create(id, viewSize) 
    local view = AnniDropTaskView.new()
    Drequire("game.anniversary11.DropTask.AnniDropTaskView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function AnniDropTaskView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11Drop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")

    self.ctrl = require("game.anniversary11.DropTask.AnniDropTaskController").getInstance()
    self.m_id = id
    local actObj = ActivityController:call("getActObj", tostring(id))
	if not actObj then
		return false
	end
    self.m_isInit = true
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000
    self.ctrl:reqData()
    return true
end

function AnniDropTaskView:refreshView()
    self.m_data = self.ctrl:getInfo()
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000
    self.m_itemId = self.m_data.itemId
    if atoi(self.m_itemId) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 75, true)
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

function AnniDropTaskView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function AnniDropTaskView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local actObj = ActivityController:call("getActObj", self.m_id)
        local str = actObj and actObj:getGameTickStr() or ""
        self.ui.m_labelStamp:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function AnniDropTaskView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(self.ctrl:getActDesc(),{title = getLang("53119880")})
    PopupViewController:addPopupView(view)
end

function AnniDropTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, 'MSG_ANNIDROPTASK_DATA')

    self:refreshView()
    self:updateActityTime()
    self.ctrl:saveRedPoint()
end

function AnniDropTaskView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self, "MSG_ANNIDROPTASK_DATA")
end

return AnniDropTaskView