----------------------------
-- Author: Elex
-- Date: 2024-10-23 Wednesday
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
local ArmedStateNewView_ui = class("ArmedStateNewView_ui")

--#ui propertys


--#function
function ArmedStateNewView_ui:create(owner, viewType, paramTable)
	local ret = ArmedStateNewView_ui.new()
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(518, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ArmedStateView_New.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmedStateNewView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "10200464")
end

function ArmedStateNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmedStateNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmedStateNewView_ui:onPrizeShowClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPrizeShowClick", pSender, event)
end

function ArmedStateNewView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function ArmedStateNewView_ui:onSkillButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillButton1Click", pSender, event)
end

function ArmedStateNewView_ui:onSkillButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillButton2Click", pSender, event)
end

function ArmedStateNewView_ui:onSkillButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillButton3Click", pSender, event)
end

function ArmedStateNewView_ui:onSkillButton4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillButton4Click", pSender, event)
end

function ArmedStateNewView_ui:onSkillButton5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillButton5Click", pSender, event)
end

function ArmedStateNewView_ui:onMoreSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreSkillClick", pSender, event)
end

function ArmedStateNewView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ArmedStateNewView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

return ArmedStateNewView_ui

