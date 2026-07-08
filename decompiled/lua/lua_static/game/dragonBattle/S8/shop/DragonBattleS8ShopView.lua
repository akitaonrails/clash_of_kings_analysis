-- s8巨龙商店界面
local DragonBattleS8ShopView = class("DragonBattleS8ShopView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ShopView.__index = DragonBattleS8ShopView

function DragonBattleS8ShopView:create()
	local view = DragonBattleS8ShopView.new()
	Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS8ShopView:initView()
	self.size = self.ui.m_listNode:getContentSize()
	self.m_tab = 0
	self:initTabIcon()
	self:onBtnRight()
	return true
end

function DragonBattleS8ShopView:initTabIcon()
	local ctrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	local currId = ctrl:getCurrenceIcon(1)
	utils.resetItemIcon(self.ui.m_juanSpr1, currId)
	currId = ctrl:getCurrenceIcon(2)
	utils.resetItemIcon(self.ui.m_juanSpr2, currId)
end

function DragonBattleS8ShopView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function DragonBattleS8ShopView:onExit()
	
end

function DragonBattleS8ShopView:setViewByTab(tab)
	if tab == self.m_tab then 
		return
	end

	if CCCommonUtilsForLua:isFunOpenByKey("dragon_shop_best") == false and tab == 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return 
	end

	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)

	self.ui.m_listNode:removeAllChildren()
	local shopNode = Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopNode"):create(self.size, tab)
	self.ui.m_listNode:addChild(shopNode)
end

function DragonBattleS8ShopView:onBtnLeft()
	local x, y = self.ui.m_btnLeft:getPosition()
	self.ui.m_btnSprite:setPosition(cc.p(x, y))
	self:setViewByTab(1)
end

function DragonBattleS8ShopView:onBtnRight()
	local x, y = self.ui.m_btnRight:getPosition()
	self.ui.m_btnSprite:setPosition(cc.p(x, y))
	self:setViewByTab(2)
end

function DragonBattleS8ShopView:onBtnInfo()
	self.dbs11Ctrl:openDragonBattleCommonInfoView("140236", "10200645")
end

return DragonBattleS8ShopView
