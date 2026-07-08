----------------------------
-- Author: Elex
-- Date: 2024-08-16 Friday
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
local EquipmentGemInlayNewHoleView_ui = class("EquipmentGemInlayNewHoleView_ui")

--#ui propertys


--#function
function EquipmentGemInlayNewHoleView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemInlayNewHoleView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemInlayNewHoleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemInlayNewHoleView_ui:initLang()
	LabelSmoker:setText(self.m_title, "221268")
	ButtonSmoker:setText(self.m_btn, "221268")
end

function EquipmentGemInlayNewHoleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemInlayNewHoleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemInlayNewHoleView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function EquipmentGemInlayNewHoleView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

function EquipmentGemInlayNewHoleView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return EquipmentGemInlayNewHoleView_ui

