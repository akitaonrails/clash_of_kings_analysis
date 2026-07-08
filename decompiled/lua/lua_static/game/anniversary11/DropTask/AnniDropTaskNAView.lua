-- 周年庆掉落任务新兵种
local AnniDropTaskNAView = class("AnniDropTaskNAView", cc.Node)

function AnniDropTaskNAView:create(id, viewSize) 
    local view = AnniDropTaskNAView.new()
    Drequire("game.anniversary11.DropTask.AnniDropTaskNAView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function AnniDropTaskNAView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NADrop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")

    self.ctrl = require("game.anniversary11.DropTask.AnniDropTaskNAController").getInstance()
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

function AnniDropTaskNAView:refreshView()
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

function AnniDropTaskNAView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function AnniDropTaskNAView:updateStamp()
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

function AnniDropTaskNAView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271")
    params.info = self.ctrl:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function AnniDropTaskNAView:onEnter()
    registerScriptObserver(self, self.refreshView, 'MSG_ANNIDROPTASKNA_DATA')

    self:refreshView()
    self:updateActityTime()
    self.ctrl:saveRedPoint()
end

function AnniDropTaskNAView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self, "MSG_ANNIDROPTASKNA_DATA")
end

return AnniDropTaskNAView