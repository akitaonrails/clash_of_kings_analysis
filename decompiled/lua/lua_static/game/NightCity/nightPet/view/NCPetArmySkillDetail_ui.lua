----------------------------
-- Author: Elex
-- Date: 2026-03-30 Monday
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
local NCPetArmySkillDetail_ui = class("NCPetArmySkillDetail_ui")

--#ui propertys


--#function
function NCPetArmySkillDetail_ui:create(owner, viewType, paramTable)
	local ret = NCPetArmySkillDetail_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetArmySkillDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetArmySkillDetail_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "6000041")
	ButtonSmoker:setText(self.m_btnOK, "9400630")
end

function NCPetArmySkillDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetArmySkillDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetArmySkillDetail_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetArmySkillDetail_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

return NCPetArmySkillDetail_ui

