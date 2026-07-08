----------------------------
-- Author: Elex
-- Date: 2018-09-29 Saturday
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
local EquipmentInfoView_ui = class("EquipmentInfoView_ui")

--#ui propertys


--#function
function EquipmentInfoView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentInfoView_ui.new()
	CustomUtility:LoadUi("EquipmentInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentInfoView_ui:initLang()
	LabelSmoker:setText(self.m_myEquipTitle, "221100")
	LabelSmoker:setText(self.m_globalRankTitle, "221101")
	LabelSmoker:setText(self.m_localRankTitle, "221102")
	LabelSmoker:setText(self.m_curCombatPower, "221114")
	ButtonSmoker:setText(self.m_upgradeEquipBtn, "221115")
end

function EquipmentInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentInfoView_ui:onClickMyEquipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyEquipBtn", pSender, event)
end

function EquipmentInfoView_ui:onClickGlobalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobalRankBtn", pSender, event)
end

function EquipmentInfoView_ui:onClickLocalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalRankBtn", pSender, event)
end

function EquipmentInfoView_ui:onClickUpgradeEquip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeEquip", pSender, event)
end

return EquipmentInfoView_ui

