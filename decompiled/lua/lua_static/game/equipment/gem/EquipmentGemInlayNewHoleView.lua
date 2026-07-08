--[[ 
    装备宝石：镶嵌界面
    2019.11.14   Awen
 ]]
local EquipmentGemInlayNewHoleView = class("EquipmentGemInlayNewHoleView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
EquipmentGemInlayNewHoleView.__index = EquipmentGemInlayNewHoleView

function EquipmentGemInlayNewHoleView:create(info)
    local view = EquipmentGemInlayNewHoleView.new()
    Drequire("game.equipment.gem.EquipmentGemInlayNewHoleView_ui"):create(view, 0)
    if view:initView(info) then
        return view
    end
end

function EquipmentGemInlayNewHoleView:initView(info)    
    self.m_info = info
    local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(info.itemId), "icon")..".png"
	local frame = CCLoadSprite:call('getSF', iconStr)
	if frame then
		self.ui.keySprite:setSpriteFrame(frame)		
	end
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 65, true)

    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(info.itemId))
	local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
	self.ui.keyNumber:setString(tostring(cnt).."/"..1)

    self.ui.m_des:setString(getLang("52660703", getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(info.itemId), "name"))))
    return true
end

function EquipmentGemInlayNewHoleView:onCloseClick()
    self:call("closeSelf")
end

function EquipmentGemInlayNewHoleView:onBtnClick()
    require("game.equipment.gem.EquipmentGemCommand").reqHole(self.m_info.eUuid, self.m_info.pos)
    self:call("closeSelf")
end

function EquipmentGemInlayNewHoleView:onClickAddBtn()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_info.itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

return EquipmentGemInlayNewHoleView