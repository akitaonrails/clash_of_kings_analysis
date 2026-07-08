-- @Author:fenghaibin 
-- @Date: 2019-12-23
-- @Description: 连续特惠主页面

local RechargeEveryDayView = class("RechargeEveryDayView", PopupBaseView, utils.getAutoManageClass())

RechargeEveryDayView.__index = RechargeEveryDayView

function RechargeEveryDayView:ctor()
end

function RechargeEveryDayView:create()
    local view = RechargeEveryDayView.new()
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.RechargeEveryDay.RechargeEveryDayView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_viewLayer")
   -- Drequire("game.activity.RechargeEveryDay.RechargeEveryDayView_ui"):create(view, 0)
    view.ctl = require("game.activity.RechargeEveryDay.RechargeEveryDayController"):getInstance()
    if view:initView() then return view end
end


function RechargeEveryDayView:onCleanup()
	
end 
function RechargeEveryDayView:onEnter()
    self.ctl:getRefreshViewEvent():add(self.updateView,self)
    UIComponent:call("showPopupView", 1)
	self.ui.m_labelTitle:setString(getLang("176950"))
end

function RechargeEveryDayView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RechargeEveryDayView:onExit()
    self.ctl:getRefreshViewEvent():remove(self.updateView,self)
end

function RechargeEveryDayView:initView()
    self.ctl:requestInfo()
    utils.attachBackFrom(self,"57485")
    return true
end

-- 更新界面
function RechargeEveryDayView:updateView( )
    self.ui.m_timeTxt:removeAllChildren()
    local _,leftTime = ActivityController.getInstance():isActivityOpenWithTime(self.ctl:getActId())
    if leftTime and leftTime > 0 then
        local timeComp = self.m_cdComp
        if not timeComp then
            timeComp = utils.attachCDForLabel(self.ui.m_timeTxt,leftTime,nil,nil,nil,"182078")
            self:autoManageNode(timeComp)
            self.m_cdComp = timeComp
        else
            timeComp:reset(leftTime)
        end
    end

    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()
end

function RechargeEveryDayView:updateProgressView()
    local width = self.ui.m_viewLayer:getContentSize().width - 90
    -- 进度宝箱
    local _precessData = self.ctl:getProgressData()
    -- utils.dump(_precessData,"RechargeEveryDayView:updateProgressView _precessData is ") 
    if _precessData and #(_precessData) > 0 then
        local pro_len = #_precessData
        local interval = math.max( math.floor( (width - 50) / pro_len) * 0.88,98 )
        local _view = Drequire("game.activity.RechargeEveryDay.RechargeEveryDayProgressView").create(_precessData, width, interval, 680)
        if _view then
            _view:setScaleX(0.95)
            self.ui.m_nodeProgress:removeAllChildren()
            self.ui.m_nodeProgress:addChild(_view)
        end
    end
end

function RechargeEveryDayView:updateTaskView()
    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    -- utils.dump( tasksData, "RechargeEveryDayView:updateTaskView" )
    if tasksData and tasksData.taskArr then
    	tasksData.viewSize = self.ui.m_nodeTask:getContentSize()        
        local _taskListView = Drequire("game.activity.RechargeEveryDay.RechargeEveryDayTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 0)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function RechargeEveryDayView:onClickBtnFaq(pSender, event)
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("176952")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return RechargeEveryDayView