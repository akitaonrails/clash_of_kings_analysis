----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local DragonSkillTblCell_ui = class("DragonSkillTblCell_ui")

--#ui propertys


--#function
function DragonSkillTblCell_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillTblCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonSkillTblCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillTblCell_ui:initLang()
	ButtonSmoker:setText(self.m_activeBtn, "146314")
end

function DragonSkillTblCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillTblCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillTblCell_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

function DragonSkillTblCell_ui:onClickStrength(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStrength", pSender, event)
end

function DragonSkillTblCell_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

function DragonSkillTblCell_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function DragonSkillTblCell_ui:onClickActiveBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActiveBtn", pSender, event)
end

function DragonSkillTblCell_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return DragonSkillTblCell_ui

