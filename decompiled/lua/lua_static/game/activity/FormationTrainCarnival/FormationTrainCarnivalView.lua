-- @Author:fenghaibin 
-- @Date: 2020-10-29
-- @Description: 阵法活动 主页面
local FormationTrainCarnivalView = class("FormationTrainCarnivalView", PopupBaseView)

function FormationTrainCarnivalView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"EquipUpgradeCarnivalView.ccbi",0,viewSize,true,
    {"onClickBtnFaq"})
    self:initView(viewSize)
end

function FormationTrainCarnivalView:onCleanup()
    self:getMgrIns():getBoxChangeEvent():remove(self.updateProgressView,self)
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
    XEvtTimer:off("FormationTrainCarnivalView:scoreChanged")
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function FormationTrainCarnivalView:initView(viewSize)
    self.ctl = self:getMgrIns()
    self.ctl:setTaskViewSize(self.ui.m_nodeTask:getContentSize())
    utils.attachBackFrom(self,self.ctl:getActId())

    self:getMgrIns():getBoxChangeEvent():add(self.updateProgressView,self)
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    XEvtTimer:on("FormationTrainCarnivalView:scoreChanged", function()
        self:updateProgressView()
    end)
    self.ctl:reqData()
    return true
end

function FormationTrainCarnivalView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.FormationTrainCarnival.FormationTrainCarnivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function FormationTrainCarnivalView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_labelTitle:setString(getLang("9461466"))
end

function FormationTrainCarnivalView:onExit()
end

-- 更新界面
function FormationTrainCarnivalView:updateView( )

    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()

    self:updateTimer()
end

-- 更新任务列表
function FormationTrainCarnivalView:updateTaskView()

    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData then
        local _taskListView = Drequire("game.activity.FormationTrainCarnival.FormationTrainCarnivalTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 
            1,self)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function FormationTrainCarnivalView:updateProgressView()
    -- 进度宝箱
    local _precessData = self.ctl:getProgressData()
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_nodeProgress:removeAllChildren()
            self.ui.m_nodeProgress:addChild(_view)
        end
    end

    self:refreshScore()
end

function FormationTrainCarnivalView:refreshScore()
    local score = self.ctl:getMyScore() or 0
    local str = getLang("9461045", score)
    self.ui.m_myScoreLabel:setString(str)
end

function FormationTrainCarnivalView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self.ctl:getActivityEndAt(), function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_endTimerLabel:setString("")
        else
            self.ui.m_endTimerLabel:setString(getLang("105805", format_time(last)))
        end
    end)
end

function FormationTrainCarnivalView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461472")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return FormationTrainCarnivalView