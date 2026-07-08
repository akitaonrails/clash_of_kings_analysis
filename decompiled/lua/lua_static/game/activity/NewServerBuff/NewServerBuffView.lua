local NewServerBuffView = class("NewServerBuffView",
    function()
        return PopupBaseView:create()
    end
)
NewServerBuffView.__index = NewServerBuffView

function NewServerBuffView:create()
    local view = NewServerBuffView.new()
    Drequire("game.activity.NewServerBuff.NewServerBuffView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function NewServerBuffView:initView()
    self:registerTouchFuncs()
    self._controller = require("game.activity.NewServerBuff.NewServerBuffController").getInstance()
    self._controller:reqData()
    CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")
    self:setTitleName(getLang("660800"))       -- 660800=新服增益
    self._timeScheduler = nil

    local event = self._controller:getDataBackEvent()
    event:add(self.refreshView, self)

    self:refreshView()

    return true
end

function NewServerBuffView:onEnter()
end

function NewServerBuffView:refreshView()
    local leftTime = self._controller._finishTime / 1000 - GlobalData:call("getTimeStamp")
    if leftTime > 0 then
        if self._timeScheduler then
            self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
        end

        self.ui.m_tipText:setString(getLang("660803", format_time(leftTime)))
        self._timeScheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    else
        self.ui.m_tipText:setString(getLang("660804"))      --新服增益已结束
    end

    local data = self._controller:getBuffData()
    if not table.isNilOrEmpty(data) then
        self._buffData = clone(data)
        self.ui:setTableViewDataSource("m_listTableView", self._buffData)
    end
end

function NewServerBuffView:updateTime()
    local leftTime = self._controller._finishTime / 1000 - GlobalData:call("getTimeStamp")
    if leftTime > 0 then
        self.ui.m_tipText:setString(getLang("660803", format_time(leftTime)))
    else
        self.ui.m_tipText:setString(getLang("660804"))      --新服增益已结束
    end
end

function NewServerBuffView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    local event = self._controller:getDataBackEvent()
    event:remove(self.refreshView, self)
    if self._timeScheduler then
        self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
    end
end

function NewServerBuffView:onTipsButtonClick()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("660942"))
    PopupViewController:addPopupView(view)
end

function NewServerBuffView:onTouchBegan(x, y)
    return true
end

function NewServerBuffView:onTouchMoved(x, y)

end

function NewServerBuffView:onTouchEnded(x, y)
end


function NewServerBuffView:cellSizeForTable(tab, idx)
    return 640, 152
end

function NewServerBuffView:tableCellTouched(tab, cell)
end

function NewServerBuffView:onTipBtnClick()
end


return NewServerBuffView