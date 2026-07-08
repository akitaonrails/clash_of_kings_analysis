
local BaseTaskPanel = Drequire('game.TaskSystem.BaseTaskPanel')

local SevenDayTaskMainView = class("SevenDayTaskMainView",
function()
    return PopupBaseView:create()
end
)

function SevenDayTaskMainView:getUIClass()
    return "game.SevenDayTask.view.SevenDayTaskMainView_ui"
end

function SevenDayTaskMainView:initViewAfter()
    self:updateTitle()
end

function SevenDayTaskMainView:getCreateParams()
    local p = {}
    p.name = "activity_sevenday_task"
    p.isLuaConfig = true
    p.getTaskDataNetInterface = ""
    p.refreshCallback = self.refreshCallback
    p.getRewardNetInterface = ""
    p.getRewardCallback = self.getRewardCallback
    return p
end

function SevenDayTaskMainView:getRewardCallback()

end
--
function SevenDayTaskMainView:create(params)
    local view = SevenDayTaskMainView.new()
    Drequire("game.SevenDayTask.view.SevenDayTaskMainView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    end
    return nil
end

-- params 数据格式
-- {
--     title = 23123 标题
--     des = 231231 主描述
--     des2 = 13231 次描述
--     hero = {} 奖励的英雄
--     dates = [....] 7天的按钮的数据
--     tasks = [...] 任务 ，这个任务列表，可能根据任务状态的不同显示第n天的任务
-- }
function SevenDayTaskMainView:initView(params)
    self:register()
    cc.SpriteFrameCache:getInstance():addSpriteFrames("Dungeon_face/serverdaytask_face.plist")
    SevenDayTaskController.getInstance():reqNewData()
    return true
end

function SevenDayTaskMainView:updateAll(params,gotoMaxDayTab)
    self.data = params

    self:updateTitle() --标题和描述

    --此处渲染英雄界面
    self:updateHeroData()

    --此处应该渲染天数的按钮列表，当前不知道天数的样式，不知道用什么组件，暂时空着
    self:updateDates( self.data.dates )

    --任务列表
    self:updateTaskData()

    if gotoMaxDayTab then 
        local maxDay = 1
        for index = 1, 7 do
            if self.data.dates[index].status == 2 then 
                maxDay = index
            end
        end
        SevenDayTaskController.getInstance():getEvent():emit({data={index=maxDay}, eventType = "switchDate"}) 
    end
end

function SevenDayTaskMainView:register()
    -- registerScriptObserver(self, self.justUpdateTaskData, MSG_GET_REWARD_DETAIL_BACK)
end

function SevenDayTaskMainView:unregister()
    -- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

-- function SevenDayTaskController:onEvent( tbl )
--     if table.isNilOrEmpty( tbl ) then
--         return
--     end
--     if string.isNilOrEmpty(tbl.eventType) then
--         return
--     end
--     if table.isNilOrEmpty( tbl.data ) then
--         return
--     end

--     if tbl.eventType == "updateTasksWithDate" then --更新任务列表
--         self:updateTaskData()
--     end

--     if tbl.eventType == "updateDateData" then --更新天数标签数据
--         if tbl.data.index == nil then --没有指定哪天的数据，全部更新
--             self:updateDates(tbl.data,date)
--         else
--             self:updateDate(tbl.data.date, tbl.data.index)
--         end
--     end

--     if tbl.eventType == "updateHeroData" then --更新英雄奖励数据
--         self:updateHeroData(tbl.data)
--     end
-- end

--更新标题等杂项
function SevenDayTaskMainView:updateTitle()
    self.ui.m_title:setString(getLang(self.data.title))
    self.ui.m_des:setString(getLang(self.data.des))
    self.ui.m_des2:setString(getLang(self.data.des2))
end

function SevenDayTaskMainView:justUpdateTaskData()
    --更新任务列表视图
    self.ui:setTableViewDataSource("m_taskList", self.data.tasks)
end
function SevenDayTaskMainView:updateTaskData(taskDatas)
    if taskDatas ~= nil then 
        self.data.tasks = taskDatas
    end
    --更新任务列表视图
    self.ui:setTableViewDataSource("m_taskList", self.data.tasks)
end

function SevenDayTaskMainView:updateDates(dates)
    --更新所有的天数标签数据
    -- self.ui:setTableViewDataSource("m_dayList", dates)
    if self.dayBtns == nil then 
        self.dayBtns = {}
        for i = 1, 7, 1 do
            local btn = Drequire("game.SevenDayTask.view.SevenDayTaskDateTab"):create()
            btn:setPositionX((i-1)*84)
            self.ui.m_dayBtnGroup:addChild(btn)
            table.insert(self.dayBtns, btn)
        end
    end
    for i = 1, 7, 1 do
        self.dayBtns[i]:refreshCell(dates[i], i)
    end
end

-- function SevenDayTaskMainView:updateDate(date, index)
--     --更新对应天数标签数据
--     self.ui:setTableViewDataSource("m_dayList", dates)
-- end

function SevenDayTaskMainView:updateHeroData()
    --更新英雄奖励的数据
    if self.heroView == nil then 
        self.heroView = Drequire("game.SevenDayTask.view.SevenDayTaskRewardBtn"):create(self.data.hero, self.ui.m_animNode)
        self.ui.m_heroBtnContent:addChild(self.heroView)
    else
        self.heroView:updateData(self.data.hero)
    end
end

--
function SevenDayTaskMainView:onCloseBtnTouch()
    self:call('closeSelf')
end

function SevenDayTaskMainView:onCleanup()
	self:unregister()
end

function SevenDayTaskMainView:onExit()
    SevenDayTaskController.getInstance():getEvent():emit({data={}, eventType = "closeView"})
	self:unregister()
end

return SevenDayTaskMainView