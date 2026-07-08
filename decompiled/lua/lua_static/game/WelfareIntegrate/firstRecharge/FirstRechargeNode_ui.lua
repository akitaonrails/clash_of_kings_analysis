----------------------------
-- Author: Elex
-- Date: 2026-02-28 Saturday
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
local FirstRechargeNode_ui = class("FirstRechargeNode_ui")

--#ui propertys


--#function
function FirstRechargeNode_ui:create(owner, viewType, paramTable)
	local ret = FirstRechargeNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FirstRechargeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FirstRechargeNode_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc1Short, "177166")
	LabelSmoker:setText(self.m_lbDesc2Short, "52045090")
	LabelSmoker:setText(self.m_lbDesc1, "177166")
	LabelSmoker:setText(self.m_lbDesc2, "52045090")
	LabelSmoker:setText(self.m_ruleLabel, "177164")
end

function FirstRechargeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FirstRechargeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FirstRechargeNode_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function FirstRechargeNode_ui:onClickTipReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipReward", pSender, event)
end

return FirstRechargeNode_ui

