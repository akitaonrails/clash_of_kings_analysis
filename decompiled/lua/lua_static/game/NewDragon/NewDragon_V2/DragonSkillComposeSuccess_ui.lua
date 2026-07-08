----------------------------
-- Author: Elex
-- Date: 2021-04-13 Tuesday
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
local DragonSkillComposeSuccess_ui = class("DragonSkillComposeSuccess_ui")

--#ui propertys


--#function
function DragonSkillComposeSuccess_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillComposeSuccess_ui.new()
	CustomUtility:LoadUi("DragonSkillComposeSuccess.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillComposeSuccess_ui:initLang()
	ButtonSmoker:setText(self.m_getButton, "101274")
end

function DragonSkillComposeSuccess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillComposeSuccess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillComposeSuccess_ui:onClickOKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOKBtn", pSender, event)
end

return DragonSkillComposeSuccess_ui

