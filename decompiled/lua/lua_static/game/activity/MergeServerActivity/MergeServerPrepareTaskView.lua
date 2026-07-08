--[[ 
    日常奖励：作战任务界面
 ]]
local MergeServerPrepareTaskView = class("MergeServerPrepareTaskView", function() return cc.Layer:create() end)
MergeServerPrepareTaskView.__index =  MergeServerPrepareTaskView

function MergeServerPrepareTaskView:create(viewSize)
 local view = MergeServerPrepareTaskView.new()
    Drequire("game.activity.MergeServerActivity.MergeServerPrepareTaskView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize, controller) then
        return view
    end
    return false
end

function MergeServerPrepareTaskView:initView(viewSize)
    Dprint("MergeServerPrepareTaskView:initView+++")
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self.controller = require("game.activity.MergeServerActivity.MergeServerController").getInstance()

    --请求数据
    self.controller:reqData()
    self.dayIndex = 0
    return true
end

function MergeServerPrepareTaskView:onEnter()
    registerScriptObserver(self, self.refreshUI, "MergeServerPrepareTaskView:refreshUI")  
end

function MergeServerPrepareTaskView:onExit()
    unregisterScriptObserver(self, "MergeServerPrepareTaskView:refreshUI")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

-- 更新界面
function MergeServerPrepareTaskView:refreshUI( day )
    Dprint('MergeServerPrepareTaskView:refreshUI', day)
    -- 进度宝箱
    local precessData = self.controller:getBoxData()
	if precessData and #(precessData) > 0 then
        local view = Drequire("game.CommonPopup.CommonProgressView").create(precessData, 620)
        if view then
            self.ui.m_nodeReward:removeAllChildren()          
            self.ui.m_nodeReward:addChild(view)
        end
    end
    -- dump( precessData,"MergeServerPrepareTaskView:precessData")
    
    -- 一级标签
    if day then
        local curday = tolua.cast(day,"CCInteger"):getValue() + 1
        Dprint('MergeServerPrepareTaskView:refreshUI curday', curday)
        self.dayIndex = curday
        self.controller.tabArray[self.dayIndex].isSelected = true
    else
        local curday = math.min(self.controller.currDay, self.controller.maxDay)
        self.dayIndex = self.dayIndex > 0 and self.dayIndex or curday
    end
    self.controller.v_curTabDay = self.dayIndex - 1
    -- dump(self.controller.tabArray, "MergeServerPrepareTaskView:precessData")
    self.ui:setTableViewDataSource("m_tableViewTab", self.controller.tabArray)
    Dprint('MergeServerPrepareTaskView:refreshUI dayIndex', self.dayIndex)
    
    -- 任务列表
    self:refreshTask(CCInteger:create(self.dayIndex))

    -- 活动倒计时
    if not self.v_scheduleId then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshCountDown() end, 1, false)
        self:refreshCountDown()
    end
end

-- 更新任务列表
function MergeServerPrepareTaskView:refreshTask( day )
    Dprint("MergeServerPrepareTaskView:updateTask")
    if day then
        self.dayIndex = tolua.cast(day,"CCInteger"):getValue()
       -- self.ui.m_nodeTask:removeAllChildren()

        local taskDay = {
            viewSize = self.ui.m_nodeTask:getContentSize(),        
            taskArr = self.controller:getTaskDataByDay(self.dayIndex)
        }
      
        dump(taskDay, "MergeServerPrepareTaskView:updateTask aaa  "..self.dayIndex)
        if not self.taskListView then
            self.taskListView = Drequire("game.activity.MergeServerActivity.MergeServerCommonTaskView"):create(self.ui.m_nodeTask:getContentSize(), taskDay, 1)
            self.ui.m_nodeTask:addChild(self.taskListView)
        else
            self.taskListView:setData(taskDay)
        end
    end
end

-- 点击信息
function MergeServerPrepareTaskView:onClickBtnInfo( )
    Dprint("MergeServerPrepareTaskView:onClickBtnInfo") 
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("662011") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 更新倒计时
function MergeServerPrepareTaskView:refreshCountDown()
    local endTime = self.controller:getEndTime()
    local leftTime = endTime - getWorldTime()
    if leftTime < 0 then
        leftTime = 0
    end

    local timeStr = CC_SECTOA(leftTime)
    self.ui.m_CntDownLbl:setString(getLang("105805",timeStr .. " "))
end

return MergeServerPrepareTaskView