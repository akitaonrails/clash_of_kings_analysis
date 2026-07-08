----------------------------
-- Author: Elex
-- Date: 2024-08-27 Tuesday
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
local EquipmentGemInlayNewViewCell_ui = class("EquipmentGemInlayNewViewCell_ui")

--#ui propertys


--#function
function EquipmentGemInlayNewViewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemInlayNewViewCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EquipmentGemInlayNewViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemInlayNewViewCell_ui:initLang()
	LabelSmoker:setText(self.m_labelCur, "52660722")
	LabelSmoker:setText(self.m_pLabelTTF10, "115837")
end

function EquipmentGemInlayNewViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemInlayNewViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemInlayNewViewCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

return EquipmentGemInlayNewViewCell_ui

