----------------------------
-- Author: Elex
-- Date: 2020-01-10 Friday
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
local AllianceActiveSalaryRewardNode_ui = class("AllianceActiveSalaryRewardNode_ui")

--#ui propertys


--#function
function AllianceActiveSalaryRewardNode_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveSalaryRewardNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceActiveSalaryRewardNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceActiveSalaryRewardNode_ui:initLang()
	LabelSmoker:setText(self.m_lblNoDes1, "42500233")
	LabelSmoker:setText(self.m_lblNoDes2, "42500225")
	LabelSmoker:setText(self.m_lblDes3, "42500216")
	LabelSmoker:setText(self.m_lblAllianceRankDes1, "42500223")
	LabelSmoker:setText(self.m_lblAllianceRankDes2, "42500224")
end

function AllianceActiveSalaryRewardNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveSalaryRewardNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceActiveSalaryRewardNode_ui:onControlReward1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlReward1", pSender, event)
end

function AllianceActiveSalaryRewardNode_ui:onControlReward2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlReward2", pSender, event)
end

return AllianceActiveSalaryRewardNode_ui

