
local FactionTaskMainView = class("FactionTaskMainView", 
	function()
        return PopupBaseView:create()
	end)
FactionTaskMainView.__index =  FactionTaskMainView

function FactionTaskMainView:create(viewSize)
    local view = FactionTaskMainView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionTaskMainView.ccbi",1,nil,true,{
		"onClickTips"}
	)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function FactionTaskMainView:initView(viewSize)
    self.ctl = Drequire("game.NewWorld.task.FactionTaskController").getInstance()
    self.ctl:setTaskViewSize(self.ui.m_nodeTask:getContentSize())
    self.ui.m_titleTxt:setString(getLang("52248047"))
    return true
end

function FactionTaskMainView:onEnter()
    self.ctl:reqData(function()
        self:updateView()
    end)
    self:updateView()
end

function FactionTaskMainView:onExit()
end

-- 更新界面
function FactionTaskMainView:updateView( )
    -- 任务列表
    self:updateTaskView()
end

-- 更新任务列表
function FactionTaskMainView:updateTaskView()
    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.ctl:getTaskData()
    if tasksData then
        local _taskListView = Drequire("game.NewWorld.task.FactionTaskShowTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 
            0)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function FactionTaskMainView:onClickTips()
	local params = {}
    params.title = getLang("138056")
    params.info = getLang("52248013")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return FactionTaskMainView