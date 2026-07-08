-- @Author:fenghaibin 
-- @Date: 2020-07-09
-- @Description: 全民挖宝主页面

local EveryoneDigGemView = class("EveryoneDigGemView", PopupBaseView)
function EveryoneDigGemView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"EveryoneDigGemView.ccbi",0,viewSize,true,
    {"onClickBtnFaq"})
    self:initView(viewSize)
end

function EveryoneDigGemView:onCleanup()
    self.ctl:getBoxChangeEvent():remove(self.updateProgressView,self)
    self.ctl:getRefreshViewEvent():remove(self.updateView,self)
end

function EveryoneDigGemView:initView(viewSize)
    self.ctl = self:getMgrIns()
    self.ctl:setTaskViewSize(self.ui.m_nodeTask:getContentSize())
    utils.attachBackFrom(self,self.ctl:getActId())
    self.ctl:getBoxChangeEvent():add(self.updateProgressView,self)
    self.ctl:getRefreshViewEvent():add(self.updateView,self)
    self.ctl:reqData()
    return true
end

function EveryoneDigGemView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.EveryoneDigGem.EveryoneDigGemMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function EveryoneDigGemView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_labelTitle:setString(getLang("50005001"))
    XEvtTimer:on("EveryoneDigGemView:scoreChanged", function()
        self:updateProgressView()
    end)
    self:updateProgressView()
    self:updateTimer()
end

function EveryoneDigGemView:onExit()
    XEvtTimer:off("EveryoneDigGemView:scoreChanged")
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

-- 更新界面
function EveryoneDigGemView:updateView( )
    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()
    self:updateTimer()
end

-- 更新任务列表
function EveryoneDigGemView:updateTaskView()
    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData then
        local _taskListView = Drequire("game.activity.EveryoneDigGem.EveryoneDigGemTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 1)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function EveryoneDigGemView:updateProgressView()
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

function EveryoneDigGemView:refreshScore()
    local score = self.ctl:getMyScore() or 0
    local str = getLang("9461045", score)
    self.ui.m_myScoreLabel:setString(str)
end

function EveryoneDigGemView:updateTimer()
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

function EveryoneDigGemView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("50005033")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return EveryoneDigGemView