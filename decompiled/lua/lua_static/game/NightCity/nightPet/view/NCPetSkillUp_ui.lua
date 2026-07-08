----------------------------
-- Author: Elex
-- Date: 2026-03-27 Friday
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
local NCPetSkillUp_ui = class("NCPetSkillUp_ui")

--#ui propertys


--#function
function NCPetSkillUp_ui:create(owner, viewType, paramTable)
	local ret = NCPetSkillUp_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetSkillUp.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetSkillUp_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "6000041")
	LabelSmoker:setText(self.m_lblDescTitle, "350274")
	LabelSmoker:setText(self.m_lblDescTitle1, "350275")
	LabelSmoker:setText(self.m_lblDescTitle2, "350276")
	LabelSmoker:setText(self.m_lblItem3, "10010063")
end

function NCPetSkillUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetSkillUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetSkillUp_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetSkillUp_ui:onClickUp1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp1", pSender, event)
end

function NCPetSkillUp_ui:onClickUp2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp2", pSender, event)
end

function NCPetSkillUp_ui:onClickUp3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp3", pSender, event)
end

return NCPetSkillUp_ui

