----------------------------
-- Author: Elex
-- Date: 2021-05-10 Monday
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
local TeamNode_ui = class("TeamNode_ui")

--#ui propertys


--#function
function TeamNode_ui:create(owner, viewType, paramTable)
	local ret = TeamNode_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftTeamNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TeamNode_ui:initLang()
	LabelSmoker:setText(self.m_capFrontText, "45000882")
	LabelSmoker:setText(self.m_pLabelTTF77, "45000267")
	LabelSmoker:setText(self.m_funTipText, "45000311")
	LabelSmoker:setText(self.m_pLabelTTF85, "681452")
	LabelSmoker:setText(self.m_pLabelTTF88, "138082")
	ButtonSmoker:setText(self.m_battleBtn, "45000271")
	ButtonSmoker:setText(self.m_managerBtn, "45000312")
	ButtonSmoker:setText(self.m_applyBtn, "45000313")
	ButtonSmoker:setText(self.m_cancalBtn, "45000314")
end

function TeamNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TeamNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TeamNode_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

function TeamNode_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function TeamNode_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

function TeamNode_ui:onClickBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBattle", pSender, event)
end

function TeamNode_ui:onClickManage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickManage", pSender, event)
end

function TeamNode_ui:onClickApply(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply", pSender, event)
end

function TeamNode_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TeamNode_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

function TeamNode_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

return TeamNode_ui

