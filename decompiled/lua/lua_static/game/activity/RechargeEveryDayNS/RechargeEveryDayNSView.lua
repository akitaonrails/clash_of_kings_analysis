-- @Author:fenghaibin 
-- @Date: 2020-06-04
-- @Description: 新服连续特惠主页面

local RechargeEveryDayNSView = class("RechargeEveryDayNSView", PopupBaseView, utils.getAutoManageClass())
RechargeEveryDayNSView.__index = RechargeEveryDayNSView

function RechargeEveryDayNSView:create()
    local view = RechargeEveryDayNSView.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.RechargeEveryDayNS.RechargeEveryDayNSView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_viewLayer")

  --  utils.getExtendClass( "Template_ui" ):create(view,"RechargeEveryDayNSView.ccbi",0,viewSize,true,{"onClickBtnFaq"})
    view.ctl = require("game.activity.RechargeEveryDayNS.RechargeEveryDayNSMgr"):getInstance()
    if view:initView() then return view end
end

function RechargeEveryDayNSView:onEnter()
    self.ctl:getRefreshViewEvent():add(self.updateView,self)
    UIComponent:call("showPopupView", 1)
	self.ui.m_labelTitle:setString(getLang("9900438"))   -- 9900438=每日特惠
end

function RechargeEveryDayNSView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RechargeEveryDayNSView:onExit()
    self.ctl:getRefreshViewEvent():remove(self.updateView,self)
end

function RechargeEveryDayNSView:initView()
    self.ctl:requestInfo()
    utils.attachBackFrom(self,"57547")
   
    return true
end

function RechargeEveryDayNSView:onCleanup()
	
end 

-- 更新界面
function RechargeEveryDayNSView:updateView( )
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
    -- 任务列表
    self:updateTaskView()
end

function RechargeEveryDayNSView:updateTaskView()
    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData and tasksData.taskArr then
    	tasksData.viewSize = self.ui.m_nodeTask:getContentSize()        
        local _taskListView = Drequire("game.activity.RechargeEveryDay.RechargeEveryDayTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 0)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function RechargeEveryDayNSView:onClickBtnFaq(pSender, event)
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9900440")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return RechargeEveryDayNSView