
local ExtendBuildView = class("ExtendBuildView", PopupBaseView)

function ExtendBuildView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"EquipUpgradeCarnivalView.ccbi",0,viewSize,true,
    {"onClickBtnFaq"})
    self:initView(viewSize)
end

function ExtendBuildView:onCleanup()
    self:getMgrIns():getBoxChangeEvent():remove(self.updateProgressView,self)
end

function ExtendBuildView:initView(viewSize)
    self.ctl = self:getMgrIns()
    self.ctl:setTaskViewSize(self.ui.m_nodeTask:getContentSize())
    utils.attachBackFrom(self,self.ctl:getActId())

    self:getMgrIns():getBoxChangeEvent():add(self.updateProgressView,self)
    return true
end

function ExtendBuildView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ExtendBuild.ExtendBuildMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ExtendBuildView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_labelTitle:setString(getLang("9461404"))
    XEvtTimer:on("ExtendBuildView:scoreChanged", function()
        self:updateProgressView()
    end)

    self.ctl:reqData(function()
        self:updateView()
    end)
    self:updateProgressView()
    self:updateTimer()
end

function ExtendBuildView:setBottomDesc(desc_str)
    local bottomTxt = self.m_bottomTxt
    if not bottomTxt then
        bottomTxt = cc.LabelTTF:create("", "Helvetica", 20)
        bottomTxt:setPosition(cc.p(320,50))
        self.ui.m_bottom:addChild(bottomTxt)
        self.m_bottomTxt = bottomTxt
    end

    bottomTxt:setString(desc_str)
end

function ExtendBuildView:onExit()
    XEvtTimer:off("ExtendBuildView:scoreChanged")
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

-- 更新界面
function ExtendBuildView:updateView( )

    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()

    self:updateTimer()
end

-- 更新任务列表
function ExtendBuildView:updateTaskView()

    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData then
        local _taskListView = Drequire("game.activity.ExtendBuild.ExtendBuildTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 
            1,self)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function ExtendBuildView:updateProgressView()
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

function ExtendBuildView:refreshScore()
    local score = self.ctl:getMyScore() or 0
    local str = getLang("9461045", score)
    self.ui.m_myScoreLabel:setString(str)
end

function ExtendBuildView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self.ctl:getActivityEndAt(), function(last)
        if not tolua.isnull(self) then
            if last < 0 then
                if self.timerId then
                    XEvtTimer:cancelTimer(self.timerId)
                    self.timerId = nil
                end
                self.ui.m_endTimerLabel:setString("")
            else
                self.ui.m_endTimerLabel:setString(getLang("105805", format_time(last)))
            end
        end
    end)
end

function ExtendBuildView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461409")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return ExtendBuildView