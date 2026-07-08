-- @Author: tangwen
-- @Desc:   随选奖池预览界面
-- @Note:   None

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local RandomBuyPoolPreview = class("RandomBuyPoolPreview", PopupBaseView)

function RandomBuyPoolPreview:ctor(data)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"RandomBuyPoolPreview.ccbi",0,viewSize,true,{"onCloseButtonClick"})
    self:initView(data)
end

function RandomBuyPoolPreview:closeSelf(  )
	local t_data = self.m_data
	PopupViewController:call("removePopupView", self)

	local view = Drequire("game.activity.RandomBuy.RandomBuyGoodsPreview"):create(t_data)
    PopupViewController:addPopupView(view)
end

function RandomBuyPoolPreview:initView(data)
	self.m_data = data
	self:initTableView()
	local r = table.findAll( data.goodsArray, function ( cur )
		return utils.tellLimitTimes( cur.allRefreshTimes )
	end )
	self:setTableViewDataSource("m_contentTable", r)
	self.ui.m_titleTTF:setString( getLang( '169941' ) )
	self:registerTouchFuncs()
    return true
end

function RandomBuyPoolPreview:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RandomBuyPoolPreview:onTouchMoved(x, y)

end

function RandomBuyPoolPreview:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function RandomBuyPoolPreview:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.RandomBuy.RandomBuyPoolPreviewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "RandomBuyPoolPreviewCell")
end

function RandomBuyPoolPreview:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function RandomBuyPoolPreview:onCloseButtonClick(  )
	self:closeSelf()
end

return RandomBuyPoolPreview