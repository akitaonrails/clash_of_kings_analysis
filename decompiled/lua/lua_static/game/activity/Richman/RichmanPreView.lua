-- @Author:fenghaibin 
-- @Date: 2022-03-11
-- @Description: cok大富翁活动 奖励预览

local RichmanPreView = class("RichmanPreView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function RichmanPreView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanPreView.ccbi",0,nil,true,
    {'onClickClose'})
	self:initView()
end

function RichmanPreView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

function RichmanPreView:initView()
    self.ui.m_titleTxt:setString(getLang('671114'))
    self:registerTouchFuncs()

    self:initTableView()
    self:refreshCellList()
end

function RichmanPreView:onCleanup()
end

function RichmanPreView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function RichmanPreView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function RichmanPreView:onTouchMoved(x, y)
    self.touchedInView = false
end

function RichmanPreView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function RichmanPreView:onEnter()
end

function RichmanPreView:onExit()
end

function RichmanPreView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.Richman.RichmanPreViewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "RichmanPreViewCell")
end

function RichmanPreView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function RichmanPreView:refreshCellList()
    self.m_data = self:getMgrIns():getPreviewData()
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", self.m_data)
	if not self.m_hadInit then
		self.m_hadInit = true
        self.m_oriOffset = self.ui.m_contentTable:getContentOffset()
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function RichmanPreView:cellSizeForTable(tab, idx)
    local index = idx + 1
	local width, height = 555, 60
    local cellData = self.m_data[index]
    if not table.isNilOrEmpty(cellData) then
        local itemCount = #self.m_data[index]
        height = height + math.ceil(itemCount / 5) * 100
    end
    return width, height
end

return RichmanPreView