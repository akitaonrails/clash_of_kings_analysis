----------------------------
-- Author: Elex
-- Date: 2024-11-15 Friday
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
local EquipmentGemDecomposingView_ui = class("EquipmentGemDecomposingView_ui")

--#ui propertys


--#function
function EquipmentGemDecomposingView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemDecomposingView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemDecomposingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemDecomposingView_ui:initLang()
	LabelSmoker:setText(self.m_title, "52132216")
	LabelSmoker:setText(self.m_des, "52660717")
	ButtonSmoker:setText(self.m_btn1, "52660718")
	ButtonSmoker:setText(self.m_btn2, "52660719")
end

function EquipmentGemDecomposingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemDecomposingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemDecomposingView_ui:onDecomposingClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDecomposingClick", pSender, event)
end

function EquipmentGemDecomposingView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function EquipmentGemDecomposingView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return EquipmentGemDecomposingView_ui

