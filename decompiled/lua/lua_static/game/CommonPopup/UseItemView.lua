-- @Author:fenghaibin 
-- @Date: 2022-08-02
-- @Description: 使用道具
local UseItemView = class("UseItemView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function UseItemView:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"UseItemView.ccbi",0,nil,true,
    {'onOkButtonClick','onNoButtonClick'})
	self:initView(param)
    self:registerTouchFuncs()
end

function UseItemView:initView(param)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_noButton, getLang("108532"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("4249153"))
    self:initTableView()
    self:refreshView(param)
end

function UseItemView:refreshView(param)
    local titleName = param.title or '52560003'
    self.ui.m_desLabel:setString(getLang(titleName))
	if not table.isNilOrEmpty( param.data ) then
		self.m_data = param.data
        local offset = self.ui.m_contentTable:getContentOffset()
        self:setTableViewDataSource("m_contentTable", self.m_data)
        if not self.m_hadInitTableView then
            self.m_hadInitTableView = true
        else
            self.ui.m_contentTable:setContentOffset(offset)
        end  
	end
end

function UseItemView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.CommonPopup.UseItemCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "UseMultySpeedCell")
end

function UseItemView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function UseItemView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function UseItemView:onTouchMoved(x, y)
end

function UseItemView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function UseItemView:onNoButtonClick()
    self:closeSelf()
end

function UseItemView:onOkButtonClick()
    if self.m_data then
        for _, v in ipairs(self.m_data) do
            ToolController:call("useTool", atoi(v.itemId), v.itemNum, true)
        end
    end
    self:closeSelf()
end

function UseItemView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

return UseItemView