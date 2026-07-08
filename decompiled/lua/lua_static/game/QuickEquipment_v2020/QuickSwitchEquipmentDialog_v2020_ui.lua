----------------------------
-- Author: Elex
-- Date: 2020-12-02 Wednesday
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
local QuickSwitchEquipmentDialog_v2020_ui = class("QuickSwitchEquipmentDialog_v2020_ui")

--#ui propertys


--#function
function QuickSwitchEquipmentDialog_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickSwitchEquipmentDialog_v2020_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("QuickSwitchEquipmentDialog_v2020.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickSwitchEquipmentDialog_v2020_ui:initLang()
	LabelSmoker:setText(self.m_graphemeTTF, "550070")
	LabelSmoker:setText(self.m_glassTTF, "550070")
	LabelSmoker:setText(self.m_dragonTTF, "550070")
	LabelSmoker:setText(self.m_arrayTTF, "164070")
	LabelSmoker:setText(self.txt_check, "169809")
	LabelSmoker:setText(self.m_setLabel, "660605")
	ButtonSmoker:setText(self.m_btnConfig, "550075")
	ButtonSmoker:setText(self.m_btnOK, "4249153")
	ButtonSmoker:setText(self.m_btnCancel, "108532")
	ButtonSmoker:setText(self.m_btnGo, "106228")
end

function QuickSwitchEquipmentDialog_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickSwitchEquipmentDialog_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickSwitchEquipmentDialog_v2020_ui:onClickBtnConfig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnConfig", pSender, event)
end

function QuickSwitchEquipmentDialog_v2020_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function QuickSwitchEquipmentDialog_v2020_ui:onClickBtnCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCancel", pSender, event)
end

function QuickSwitchEquipmentDialog_v2020_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function QuickSwitchEquipmentDialog_v2020_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return QuickSwitchEquipmentDialog_v2020_ui

