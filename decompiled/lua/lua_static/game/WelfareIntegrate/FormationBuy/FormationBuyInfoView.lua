-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 积分获取

local FormationBuyInfoView = class("FormationBuyInfoView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function FormationBuyInfoView:create(data)
    local view = FormationBuyInfoView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FormationBuyInfoView.ccbi",0,viewSize,true)
    if view:initView(data) then
        return view
    end
end

function FormationBuyInfoView:initView(data)
    self.m_data = data
    self.ui.m_titleTxt:setString(getLang("52122119")) --52122119=获取钥匙解锁额外奖励
    self.ui.m_bottomDes1:setString(getLang('52122118'))
    self:registerTouchFuncs()
    self:initTableView()
    self:refreshView(data)
	return true
end

function FormationBuyInfoView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.FormationBuy.FormationBuyInfoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "FormationBuyInfoCell")
end

function FormationBuyInfoView:refreshView(data)
    self:setTableViewDataSource("m_contentTable", data)
end

function FormationBuyInfoView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FormationBuyInfoView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FormationBuyInfoView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function FormationBuyInfoView:onTouchMoved(x, y)
end

function FormationBuyInfoView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

return FormationBuyInfoView