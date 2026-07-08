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
local EquipmentGemBonusView_ui = class("EquipmentGemBonusView_ui")

--#ui propertys


--#function
function EquipmentGemBonusView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusView_ui.new()
	CustomUtility:LoadUi("EquipmentGemBonusView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52660708")
end

function EquipmentGemBonusView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemBonusView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return EquipmentGemBonusView_ui

