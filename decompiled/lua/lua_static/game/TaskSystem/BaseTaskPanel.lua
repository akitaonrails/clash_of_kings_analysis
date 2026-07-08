
local BaseTaskPanel = class("BaseTaskPanel",
function()
    return PopupBaseView:create()
end
)

function BaseTaskPanel:create(params)
    local view = SevenDayTaskMainView.new()
    Drequire(self:getUIClass()):create(view, 0)
    if view:initView(params) then
        return view
    end
    return nil
end

function BaseTaskPanel:initView()
    local p = self:getCreateParams()
    TaskSystem.getInstance():getTaskData(p.name, 
                            p.isLuaConfig, 
                            p.getTaskDataNetInterface,
                            p.getTaskDataNetParams,
                            p.refreshCallback,
                            p.getRewardNetInterface,
                            p.getRewardCallback,
                            p.filterFunc,
                            p.sortFunc,
                            p.mergeDataFunc)
    self:initViewAfter()
    return true
end

--需子类重写
function BaseTaskPanel:getCreateParams()
    -- local p = {}
    -- p.name, 
    -- p.isLuaConfig, 
    -- p.getTaskDataNetInterface,
    -- p.getTaskDataNetParams,
    -- p.refreshCallback,
    -- p.getRewardNetInterface,
    -- p.getRewardCallback,
    -- p.filterFunc,
    -- p.sortFunc,
    -- p.mergeDataFunc
    -- return p
end

function BaseTaskPanel:refreshCallback(taskDatas)
    self:updateTaskTableView(taskDatas)
end

--更新任务列表
function BaseTaskPanel:updateTaskTableView(taskDatas)
    self.ui:setTableViewDataSource("m_taskList", taskDatas)
end

--需子类重写，父类initView最后一步调用
function BaseTaskPanel:initViewAfter()

end

--需子类重写，获取生成的ui文件地址
function BaseTaskPanel:getUIClass()

end

function BaseTaskPanel:onCloseBtnTouch()
    self:call('closeSelf')
end

return BaseTaskPanel