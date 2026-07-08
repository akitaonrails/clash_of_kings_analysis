-- 狂欢绘本 任务页面
local CarnivalPictureBookTaskView = class("CarnivalPictureBookTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function CarnivalPictureBookTaskView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CarnivalPictureBookTaskView.ccbi",0,nil,true,
    {"onCloseButtonClick"})
	self:initView()
end

function CarnivalPictureBookTaskView:initView()
    self.cpbCtl = require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController"):getInstance()
    self.ui.m_titleLabel:setString(getLang("4249107"))
    self:registerTouchFuncs()
    self:initTableView()
    self:setTableView()
    return true
end

function CarnivalPictureBookTaskView:updateView(dict)
    local tbl = dictToLuaTable(dict)
	if tbl.type == "2" then
        self:setTableView()
    end
end

function CarnivalPictureBookTaskView:setTableView()
    self:setTableViewDataSource("m_listTableView", self.cpbCtl.taskArray)
end

function CarnivalPictureBookTaskView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_listTableView", 
		"game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookTaskCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "CarnivalPictureBookTaskCell")
end

function CarnivalPictureBookTaskView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function CarnivalPictureBookTaskView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function CarnivalPictureBookTaskView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function CarnivalPictureBookTaskView:onTouchMoved(x, y)
end

function CarnivalPictureBookTaskView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function CarnivalPictureBookTaskView:onCleanup()

end

function CarnivalPictureBookTaskView:onCloseButtonClick()
    self:closeSelf()
end

function CarnivalPictureBookTaskView:onEnter()
    registerScriptObserver(self, self.updateView, "CarnivalPictureBook:update")
end

function CarnivalPictureBookTaskView:onExit()
    unregisterScriptObserver(self, "CarnivalPictureBook:update")
end

return CarnivalPictureBookTaskView