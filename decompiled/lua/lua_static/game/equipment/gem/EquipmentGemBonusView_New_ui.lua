----------------------------
-- Author: Elex
-- Date: 2025-04-22 Tuesday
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
local EquipmentGemBonusView_New_ui = class("EquipmentGemBonusView_New_ui")

--#ui propertys


--#function
function EquipmentGemBonusView_New_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusView_New_ui.new()
	CustomUtility:LoadUi("EquipmentGemBonusView_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusView_New_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52660708")
end

function EquipmentGemBonusView_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusView_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemBonusView_New_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return EquipmentGemBonusView_New_ui

