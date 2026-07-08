-- @Author: tangwen
-- @Desc:   随选商品预览界面
-- @Note:   None

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local RandomBuyGoodsPreview = class("RandomBuyGoodsPreview", PopupBaseView)

function RandomBuyGoodsPreview:ctor(data)
    -- Drequire("game.tournament.RandomBuyGoodsPreview_ui"):create(self, 0)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"RandomBuyGoodsPreview.ccbi",0,viewSize,true,{"onCloseButtonClick","onRateHelp"})
    self:initView(data)
end

function RandomBuyGoodsPreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RandomBuyGoodsPreview:initView(data)
	self.m_curData = data
	self:initTableView()

	local num_per_row = 4
	local r =  {}

	for i=1,#data.goodsArray,num_per_row do
		local t = {}
		table.insert(r,t)
		local j = math.min(i+num_per_row-1,#data.goodsArray)
		for k=i,j do
			table.insert(t,data.goodsArray[k])
		end
	end

	self:setTableViewDataSource("m_contentTable", r)

	local staticTextArr = {
		{self.ui.m_titleTTF,getLang( "9461290" ) },
		{self.ui.m_timeLabel,getLang( "9461291" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	self:registerTouchFuncs()

    return true
end

function RandomBuyGoodsPreview:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RandomBuyGoodsPreview:onTouchMoved(x, y)

end

function RandomBuyGoodsPreview:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function RandomBuyGoodsPreview:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.RandomBuy.RandomBuyGoodsPreviewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "RandomBuyPoolPreviewCell")
end

function RandomBuyGoodsPreview:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function RandomBuyGoodsPreview:onCloseButtonClick( pSender )
	self:closeSelf()
end

function RandomBuyGoodsPreview:onRateHelp( pSender )
	local t_data = self.m_curData
	self:closeSelf()
	local view = Drequire("game.activity.RandomBuy.RandomBuyPoolPreview"):create(t_data)
    PopupViewController:addPopupView(view)
end

return RandomBuyGoodsPreview