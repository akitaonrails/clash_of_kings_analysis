---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包视图基类--测试用
---------------------------------------------------------------------------------------------
local PveEquipmentBaseView = class("PveEquipmentBaseView", PopupBaseView)

function PveEquipmentBaseView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBaseView.ccbi",0,nil,true)
	self:initView()
end

function PveEquipmentBaseView:initView()
    local v_sz = self.ui.m_bagLayer:getContentSize()
    local content_node = Drequire("game.PveEquipment.View.PveEquipmentBagView"):create(v_sz)
    self.ui.m_bagLayer:addChild(content_node)
    return true
end

function PveEquipmentBaseView:onEnter()
    self.ui.m_titleTxt:setString('PVE Equipment Test')
    UIComponent:call("showPopupView", 1)
end

return PveEquipmentBaseView
