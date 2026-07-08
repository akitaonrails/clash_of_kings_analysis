-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 成就页面

local MonopolyTaskView = class("MonopolyTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function MonopolyTaskView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanTaskView.ccbi",0,nil,true,
    {'onClickClose'})
	self:initView(params)
end

function MonopolyTaskView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = MonopolyController:getInstance()
    end
    return self.m_mgrIns
end

function MonopolyTaskView:initView(params)
    self.ui.m_titleTxt:setString(getLang('351370'))
    self:registerTouchFuncs()
    self.m_params = params
    self:initTableView()
    -- self:refreshView()
end

function MonopolyTaskView:onEnter()
    self:getMgrIns():getEvent(Events.MonopolyOnReceiveTask):add(self.refreshView,self)
    self:getMgrIns():getEvent(Events.MonopolyOnReceive):add(self.refreshBox,self)
    self:getMgrIns():getEvent(Events.MonopolyOnTaskData):add(self.refreshView,self)
    self:getMgrIns():reqTaskData()
end

function MonopolyTaskView:onExit()
    self:getMgrIns():getEvent(Events.MonopolyOnReceiveTask):remove(self.refreshView,self)
    self:getMgrIns():getEvent(Events.MonopolyOnReceive):remove(self.refreshBox,self)
    self:getMgrIns():getEvent(Events.MonopolyOnTaskData):remove(self.refreshView,self)
    
    self:getMgrIns():getEvent(Events.MonopolyUpdateStroreItem):emit()
end

function MonopolyTaskView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function MonopolyTaskView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function MonopolyTaskView:onTouchMoved(x, y)
    self.touchedInView = false
end

function MonopolyTaskView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function MonopolyTaskView:refreshView()
    local process = self:getMgrIns():getCurDataMem('process')
    self.ui.m_scoreTxt:setString(getLang('351376', process))
    self:refreshCellList()
    self:refreshBox()
end

function MonopolyTaskView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.Monopoly.MonopolyTaskCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "RichmanTaskCell")
end

function MonopolyTaskView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function MonopolyTaskView:refreshCellList(data)
    local cellListData = self:getMgrIns():getTaskList()
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", cellListData)
	if not self.m_hadInit then
		self.m_hadInit = true
        self.m_oriOffset = self.ui.m_contentTable:getContentOffset()
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function MonopolyTaskView:refreshBox(  )
    local _precessData = self:getMgrIns():getProgressData()
    if _precessData and #(_precessData) > 0 then
        local listWidth = 640
        local interval = listWidth * 0.9 / #(_precessData)
        interval = interval > 100 and interval or 100
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, listWidth, interval)
        if _view then
            _view:setScale(0.8)
            self.ui.m_boxNode:removeAllChildren()
            self.ui.m_boxNode:addChild(_view)
        end
    end
end

return MonopolyTaskView