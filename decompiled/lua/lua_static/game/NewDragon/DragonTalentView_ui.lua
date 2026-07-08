----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local DragonTalentView_ui = class("DragonTalentView_ui")

--#ui propertys


--#function
function DragonTalentView_ui:create(owner, viewType, paramTable)
	local ret = DragonTalentView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonTalentView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTalentView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "164820")
end

function DragonTalentView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTalentView_ui:onAddPointButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddPointButtonClick", pSender, event)
end

function DragonTalentView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function DragonTalentView_ui:onOneButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneButtonClick", pSender, event)
end

function DragonTalentView_ui:onSkillReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillReset", pSender, event)
end

function DragonTalentView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return DragonTalentView_ui

