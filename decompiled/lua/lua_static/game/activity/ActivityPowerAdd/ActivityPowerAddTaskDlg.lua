----------------------------
-- ActivityPowerAddTaskDlg
-- 战力提升：推荐实力弹窗
----------------------------

local ActivityPowerAddTaskDlg = class(
    "ActivityPowerAddTaskDlg",
    function()
        return PopupBaseView:create()
    end
)

ActivityPowerAddTaskDlg.__index = ActivityPowerAddTaskDlg

function ActivityPowerAddTaskDlg:create(curPower)
    local view = ActivityPowerAddTaskDlg.new()
    Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddTaskDlg_ui"):create(view, 1)

    if view:initView(curPower) then
        return view
    end

    return nil
end

function ActivityPowerAddTaskDlg:ctor()
    self.m_arrTaskList = {}
end

function ActivityPowerAddTaskDlg:onEnter()
    registerScriptObserver(self, self.closeSelf, "MsgActivityPowerAddCloseTaskDlg")
end

function ActivityPowerAddTaskDlg:onExit()
    unregisterScriptObserver(self, "MsgActivityPowerAddCloseTaskDlg")
end

function ActivityPowerAddTaskDlg:initView(curPower)
    self.curPower = curPower
    if self.ui and self.ui.m_lblTitle then
        -- 弹窗标题
        self.ui.m_lblTitle:setString(getLang("53152912"))
    end

    if self.ui and self.ui.m_lblSubTitle1 then
        -- 左侧：任务
        self.ui.m_lblSubTitle1:setString(getLang("53152917"))
    end

    if self.ui and self.ui.m_lblSubTitle2 then
        -- 右侧：当前实力
        self.ui.m_lblSubTitle2:setString(getLang("53152916"))
    end

    self.m_arrTaskList = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('powerImprove')
    for i, v in pairs(xmlData) do
        v.curPower = self.curPower
        table.insert(self.m_arrTaskList, v)
    end
    
    self:updateTaskList()
    return true
end

function ActivityPowerAddTaskDlg:updateTaskList()
    if self.ui then
        self.ui:setTableViewDataSource("m_tableView", self.m_arrTaskList)
    end
end

function ActivityPowerAddTaskDlg:onCloseButtonClick()
    local totalPower = GlobalData:call("getPlayerInfo"):call("getTotalPower")
    LogController:sendUserBehaviorEvent("power_improve", 0, "", "", "", "itemlist_close")
    self:closeSelf()
end

return ActivityPowerAddTaskDlg

