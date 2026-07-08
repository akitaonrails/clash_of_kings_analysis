-- 绿服周卡/月卡任务视图
local GreenServerCardTaskView = class("GreenServerCardTaskView", PopupBaseView)

function GreenServerCardTaskView:create(ctrl)
    local view = GreenServerCardTaskView.new()
    Drequire("game.GreenServerCard.GreenServerCardTaskView_ui"):create(view, 0)
    if view:initView(ctrl) == false then
        return nil
    end
    return view
end

function GreenServerCardTaskView:onEnter()
    gNotifierCenter:listen("GreenServerCardView_refresh", self.refreshUI, self)
end

function GreenServerCardTaskView:onExit()
    gNotifierCenter:ignore("GreenServerCardView_refresh", self.refreshUI, self)
end

function GreenServerCardTaskView:initView(ctrl)
    self.m_ctrl = ctrl
    self:refreshView()
    return true
end

function GreenServerCardTaskView:refreshView()
    local data = self.m_ctrl:getData()
    if not data then
        return
    end
    self.m_taskList = data.tasks
    for _, v in ipairs(self.m_taskList) do
        local taskId = tostring(v.taskId or v.id)
        local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_green_card_task", taskId)
        v.xmlData = xmlData
    end

    self.ui:setTableViewDataSource("m_tableView", self.m_taskList)
end

function GreenServerCardTaskView:onCloseButtonClick()
    self:closeSelf()
end


return GreenServerCardTaskView
