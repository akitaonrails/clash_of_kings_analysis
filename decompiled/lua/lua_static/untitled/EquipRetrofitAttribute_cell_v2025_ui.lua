----------------------------
-- Author: Elex
-- Date: 2025-07-04 Friday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local EquipRetrofitAttribute_cell_v2025_ui = class("EquipRetrofitAttribute_cell_v2025_ui")

--#ui propertys


--#function
function EquipRetrofitAttribute_cell_v2025_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitAttribute_cell_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipRetrofitAttribute_cell_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitAttribute_cell_v2025_ui:initLang()
	LabelSmoker:setText(self.m_pLabelProperty, "5600231")
	LabelSmoker:setText(self.m_pLabelElevation, "5600245")
	LabelSmoker:setText(self.m_pLabelCurrent, "5600244")
	LabelSmoker:setText(self.m_pLabelCurrent1, "5600244")
	ButtonSmoker:setText(self.m_btnUp, "52376269")
end

function EquipRetrofitAttribute_cell_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitAttribute_cell_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitAttribute_cell_v2025_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function EquipRetrofitAttribute_cell_v2025_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

return EquipRetrofitAttribute_cell_v2025_ui

