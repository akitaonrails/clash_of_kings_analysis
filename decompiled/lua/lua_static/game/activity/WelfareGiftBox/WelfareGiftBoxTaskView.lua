-- 福利礼盒 任务页面

local WelfareGiftBoxTaskView = class("WelfareGiftBoxTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function WelfareGiftBoxTaskView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"WelfareGiftBoxTaskView.ccbi",0,nil,true,
    {"onCloseButtonClick", "onClickGetAll"})
	self:initView()
end

function WelfareGiftBoxTaskView:initView()
    self.ui.m_titleLabel:setString(getLang("9461627"))
    self:registerTouchFuncs()
    self:getMgrIns():getInitViewEventEvent():add(self.updateView,self)
    self:initTableView()
    self:updateView()
    return true
end

function WelfareGiftBoxTaskView:updateView()
    self.ui.m_btnGetAll:setEnabled(self:getMgrIns():getTaskTotalCoin() > 0)
    self.ui.m_lblcoin:setString("x" .. self:getMgrIns():getTaskTotalCoin() .. getLang("660582"))
    local data = self:getMgrIns():getTaskData()
    self:setTableViewDataSource("m_listTableView", data)
end

function WelfareGiftBoxTaskView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.WelfareGiftBox.WelfareGiftBoxMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function WelfareGiftBoxTaskView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_listTableView", 
		"game.activity.WelfareGiftBox.WelfareGiftBoxTaskCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "WelfareGiftBoxTaskCell")
end

function WelfareGiftBoxTaskView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function WelfareGiftBoxTaskView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function WelfareGiftBoxTaskView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function WelfareGiftBoxTaskView:onTouchMoved(x, y)
end

function WelfareGiftBoxTaskView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function WelfareGiftBoxTaskView:onCleanup()
    self:getMgrIns():getInitViewEventEvent():remove(self.updateView,self)
end

function WelfareGiftBoxTaskView:onCloseButtonClick()
    self:closeSelf()
end

function WelfareGiftBoxTaskView:onClickGetAll()
    self:getMgrIns():reqQuickFinishTask()
end

return WelfareGiftBoxTaskView