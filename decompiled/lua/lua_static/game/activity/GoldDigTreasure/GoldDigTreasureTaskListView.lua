-- @Author:fenghaibin 
-- @Date: 2020-03-19
-- @Description: 黄金探宝任务公示列表
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local GoldDigTreasureTaskListView = class("GoldDigTreasureTaskListView", PopupBaseView)

function GoldDigTreasureTaskListView:create(data)
	local view = GoldDigTreasureTaskListView.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(view,"GoldDigTreasureTaskListView.ccbi",0,viewSize,true)

	if view:initView(data) then 
    	return view 
    end
end

function GoldDigTreasureTaskListView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GoldDigTreasureTaskListView:initView(data)
	self.m_curData = data
	self:initTableView()
	self:setTableViewDataSource("m_contentTable", data)
	self.ui.m_titleTxt:setString(getLang( "9461342" )) 	--9461342=本期任务列表
	self:registerTouchFuncs()
    return true
end

function GoldDigTreasureTaskListView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function GoldDigTreasureTaskListView:onTouchMoved(x, y)

end

function GoldDigTreasureTaskListView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function GoldDigTreasureTaskListView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.GoldDigTreasure.GoldDigTreasureTaskListCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		10, "GoldDigTreasureTaskListCell")
end

function GoldDigTreasureTaskListView:setTableViewDataSource(tvName, data)
	utils.dump(data,"setTableViewDataSource")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return GoldDigTreasureTaskListView