
local EquipUpgradeCarnivalView = class("EquipUpgradeCarnivalView", 
	function()
        return PopupBaseView:create()
	end)
EquipUpgradeCarnivalView.__index =  EquipUpgradeCarnivalView

function EquipUpgradeCarnivalView:create(viewSize)
 local view = EquipUpgradeCarnivalView.new()
    Drequire("game.activity.EquipUpgradeCarnival.EquipUpgradeCarnivalView_ui"):create(view, 1, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function EquipUpgradeCarnivalView:initView(viewSize)
    Dprint("EquipUpgradeCarnivalView:initView+++")
    -- CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self.ctl = Drequire("game.activity.EquipUpgradeCarnival.EquipUpgradeCarnivalController").new()
    self.ctl:setTaskViewSize(self.ui.m_nodeTask:getContentSize())
    utils.attachBackFrom(self,"57403")
    return true
end

function EquipUpgradeCarnivalView:onEnter()
    -- XEvtTimer:on("EquipUpgradeCarnivalView:taskTypeChanged", function()
    --     self:updateTaskView()
    -- end)
    XEvtTimer:on("EquipUpgradeCarnivalView:scoreChanged", function()
        self:updateProgressView()
    end)

    self.ctl:reqData(function()
        if not tolua.isnull(self) then
            self:updateView()
        end
    end)
    self:updateView()
end

function EquipUpgradeCarnivalView:onExit()
    XEvtTimer:off("EquipUpgradeCarnivalView:scoreChanged")
    unscheduleLuaScriptFunc(self.entry)
end

-- 更新界面
function EquipUpgradeCarnivalView:updateView( )

    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()

    self:updateTimer()
end

-- 更新任务列表
function EquipUpgradeCarnivalView:updateTaskView()

    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData then
        local _taskListView = Drequire("game.activity.EquipUpgradeCarnival.EquipUpgradeCarnivalTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 
            1)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function EquipUpgradeCarnivalView:updateProgressView()
    -- 进度宝箱
    local _precessData = self.ctl:getProgressData()
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_nodeProgress:removeAllChildren()
            self.ui.m_nodeProgress:addChild(_view)
        end
    end

    local score = self.ctl:getMyScore() or 0
    local str = getLang("9461045", score)
    self.ui.m_myScoreLabel:setString(str)
end

function EquipUpgradeCarnivalView:updateTimerFunc()
    
    local   lastTime =  self.ctl:getActivityEndAt() - getTimeStamp()
     
    if lastTime < 0 then
        self.ui.m_endTimerLabel:setString("")
        unscheduleLuaScriptFunc(self.entry)
        self.entry =  nil 
    else
        self.ui.m_endTimerLabel:setString(getLang("105805", format_time(lastTime)))
    end 
    
end 

function EquipUpgradeCarnivalView:updateTimer()
   
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry =  nil 
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateTimerFunc)

end

function EquipUpgradeCarnivalView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461035")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return EquipUpgradeCarnivalView