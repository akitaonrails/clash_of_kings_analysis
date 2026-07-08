----------------------------
-- Author: Elex
-- Date: 2025-11-28 Friday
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
local NCPetDetailView_ui = class("NCPetDetailView_ui")

--#ui propertys


--#function
function NCPetDetailView_ui:create(owner, viewType, paramTable)
	local ret = NCPetDetailView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lblTab1, "52236998")
	LabelSmoker:setText(self.m_lblTab2, "52236999")
	LabelSmoker:setText(self.m_lblBtnUpStage, "190010")
end

function NCPetDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function NCPetDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function NCPetDetailView_ui:onClickInfor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfor", pSender, event)
end

function NCPetDetailView_ui:onClickBaseSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBaseSkill", pSender, event)
end

function NCPetDetailView_ui:onClickAllianceSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllianceSkill", pSender, event)
end

function NCPetDetailView_ui:onClickUpGrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpGrade", pSender, event)
end

function NCPetDetailView_ui:onClickUpStage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpStage", pSender, event)
end

function NCPetDetailView_ui:onClickModel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickModel", pSender, event)
end

function NCPetDetailView_ui:onClickPros(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPros", pSender, event)
end

function NCPetDetailView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return NCPetDetailView_ui

