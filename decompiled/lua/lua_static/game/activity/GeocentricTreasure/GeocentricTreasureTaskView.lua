-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-任务tab

-- local superClass = require("game.activity.GoldDigTreasure.GoldDigTreasureTaskView")
local GeocentricTreasureTaskView = class("GeocentricTreasureTaskView", cc.Layer)

function GeocentricTreasureTaskView:create(data, viewsize)
    local view = GeocentricTreasureTaskView.new()
    Drequire("game.activity.GeocentricTreasure.GeocentricTreasureTaskView_ui"):create(view, 0, viewsize)
    view.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GeocentricTreasureTaskView:initView(data)
    self.m_data = data
    if self.m_data then 
        self:setTableViewData()
    end
    if not self.ctl:isTaskTimeEnd() then
        self.m_needEndRefresh = true
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    end
    return true
end

function GeocentricTreasureTaskView:onCleanup( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function GeocentricTreasureTaskView:update()
    if self.m_needEndRefresh and self.ctl:isTaskTimeEnd() then
        self.m_needEndRefresh = false
        self:refreshView()
    end
end

function GeocentricTreasureTaskView:setTableViewData()
    for _,v in ipairs(self.m_data) do
        local indexFromXML = CCCommonUtilsForLua:call("getPropByIdGroup", "geo_treasure_task", v.taskId, "index")
        if not string.isNilOrEmpty(indexFromXML) then
            v.index = tonumber(indexFromXML)
        end
    end
    table.sort(self.m_data, function(a,b)
        if a.index and b.index then
            return tonumber(a.index) < tonumber(b.index)
        end
    end)

    local taskData = {}
    for _,v in ipairs(self.m_data) do
        v.rwdData = self.ctl:getRewards(v.taskReward)
        table.insert(taskData, v)
    end
    local innerContainer = self.ui.m_tableView:getChildren()[1]
    local prevePosY = innerContainer:getPositionY()
    self.ui:setTableViewDataSource("m_tableView", taskData) 
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        innerContainer:setPositionY( prevePosY )
        self.ui.m_tableView:scrollViewDidScroll(self.ui.m_tableView)
    end
end

function GeocentricTreasureTaskView:refreshView()
    local ctlData = self.ctl:getCurrentData()
    if ctlData and ctlData.taskDataArray then
        self.m_data = ctlData.taskDataArray
        self:setTableViewData() 
    end
end

function GeocentricTreasureTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, "GeocentricTreasureTask_refresh")
end

function GeocentricTreasureTaskView:onExit()
    unregisterScriptObserver(self, "GeocentricTreasureTask_refresh")
end

return GeocentricTreasureTaskView