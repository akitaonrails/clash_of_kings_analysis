----------------------------
-- Author: Elex
-- Date: 2021-03-16 Tuesday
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
local EquipmentGemRareDialog_ui = class("EquipmentGemRareDialog_ui")

--#ui propertys


--#function
function EquipmentGemRareDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRareDialog_ui.new()
	CustomUtility:LoadUi("EquipmentGemRareDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRareDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350405")
	LabelSmoker:setText(self.m_labelDes1, "350405")
end

function EquipmentGemRareDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRareDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRareDialog_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return EquipmentGemRareDialog_ui

