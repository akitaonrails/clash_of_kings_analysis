--[[
	EquipmentSmeltShopView
	装备熔炼-商城界面
]]

local EquipmentSmeltShopView = class("EquipmentSmeltShopView", PopupBaseView)

function EquipmentSmeltShopView:create()
    local view = EquipmentSmeltShopView.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopView_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function EquipmentSmeltShopView:initView()
    self.shopNode = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopNode"):create(self.ui.m_shopRoot:getContentSize())
    if self.shopNode then
        self.ui.m_shopRoot:addChild(self.shopNode)
    end

    return true
end

function EquipmentSmeltShopView:onEnter()
	self:setTitleName(getLang("10200306")) -- 10200306=天使军备库
end

function EquipmentSmeltShopView:onExit()
	
end

function EquipmentSmeltShopView:onPopupReturnClick()
	PopupViewController:call("goBackPopupView")
end

return EquipmentSmeltShopView