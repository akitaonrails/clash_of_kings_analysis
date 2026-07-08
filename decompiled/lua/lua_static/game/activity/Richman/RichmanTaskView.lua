-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 成就页面

local RichmanTaskView = class("RichmanTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function RichmanTaskView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanTaskView.ccbi",0,nil,true,
    {'onClickClose'})
	self:initView(params)
end

function RichmanTaskView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

function RichmanTaskView:initView(params)
    self.ui.m_titleTxt:setString(getLang('351370'))
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:registerTouchFuncs()
    self.m_params = params
    self:initTableView()
    self:refreshView()
end

function RichmanTaskView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function RichmanTaskView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function RichmanTaskView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function RichmanTaskView:onTouchMoved(x, y)
    self.touchedInView = false
end

function RichmanTaskView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function RichmanTaskView:refreshView()
    local process = self:getMgrIns():getCurDataMem('process')
    self.ui.m_scoreTxt:setString(getLang('351376', process))
    self:refreshCellList()
    self:refreshBox()
end

function RichmanTaskView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.Richman.RichmanTaskCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "RichmanTaskCell")
end

function RichmanTaskView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function RichmanTaskView:refreshCellList(data)
    local cellListData = self:getMgrIns():getCurDataMem('taskArr')
    table.sort(cellListData, function(a, b)
        local aCanGet = self:getMgrIns():checkTaskCanGetRwdById(a.taskId)
        local bCanGet = self:getMgrIns():checkTaskCanGetRwdById(b.taskId)
        if aCanGet ~= bCanGet then
            return aCanGet > bCanGet
        elseif atoi(a.status) ~= atoi(b.status) then
            return atoi(a.status) < atoi(b.status)
        else
            return atoi(a.taskId) < atoi(b.taskId)
        end
    end)
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", cellListData)
	if not self.m_hadInit then
		self.m_hadInit = true
        self.m_oriOffset = self.ui.m_contentTable:getContentOffset()
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function RichmanTaskView:refreshBox(  )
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

return RichmanTaskView