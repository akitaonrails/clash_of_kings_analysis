----------------------------
-- Author: Elex
-- Date: 2024-08-22 Thursday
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
local EquipmentGemRefineCostDialog_ui = class("EquipmentGemRefineCostDialog_ui")

--#ui propertys


--#function
function EquipmentGemRefineCostDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineCostDialog_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemRefineCostDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineCostDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle1, "80000016")
	ButtonSmoker:setText(self.m_btnOk, "150347")
	MarqueeSmoker:setText(self.m_labelTitle, "80000016")
end

function EquipmentGemRefineCostDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineCostDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineCostDialog_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function EquipmentGemRefineCostDialog_ui:onClickBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOk", pSender, event)
end

return EquipmentGemRefineCostDialog_ui

