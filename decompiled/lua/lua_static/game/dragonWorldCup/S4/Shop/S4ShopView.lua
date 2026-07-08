-- 世界杯S4商店界面
local S4ShopView = class("S4ShopView",
	function()
		return PopupBaseView:create()
	end
)
S4ShopView.__index = S4ShopView

function S4ShopView:create()
	local view = S4ShopView.new()
	Drequire("game.dragonWorldCup.S4.Shop.S4ShopView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function S4ShopView:initView()
	self.size = self.ui.m_listNode:getContentSize()
	self.ui.m_listNode:removeAllChildren()
	local shopNode = Drequire("game.dragonWorldCup.S4.Shop.S4ShopNode"):create(self.size)
	self.ui.m_listNode:addChild(shopNode)

	return true
end

function S4ShopView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function S4ShopView:onExit()
	
end

function S4ShopView:onBtnInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("52133277") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return S4ShopView
