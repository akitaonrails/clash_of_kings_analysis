----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local EquipmentInfoNode_ui = class("EquipmentInfoNode_ui")

--#ui propertys


--#function
function EquipmentInfoNode_ui:create(owner, viewType, paramTable)
	local ret = EquipmentInfoNode_ui.new()
	CustomUtility:LoadUi("EquipmentInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentInfoNode_ui:initLang()
	LabelSmoker:setText(self.m_rank, "221103")
	LabelSmoker:setText(self.m_combatPower, "221104")
	LabelSmoker:setText(self.m_lordPower, "221105")
	LabelSmoker:setText(self.m_heroPower, "221106")
	LabelSmoker:setText(self.m_colorTitle_1, "221108")
	LabelSmoker:setText(self.m_colorTitle_2, "221109")
	LabelSmoker:setText(self.m_colorTitle_3, "221110")
	LabelSmoker:setText(self.m_colorTitle_4, "221111")
	LabelSmoker:setText(self.m_colorTitle_5, "221112")
	LabelSmoker:setText(self.m_colorTitle_6, "221113")
	LabelSmoker:setText(self.m_mostPowerfulEquip, "221107")
end

function EquipmentInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentInfoNode_ui

