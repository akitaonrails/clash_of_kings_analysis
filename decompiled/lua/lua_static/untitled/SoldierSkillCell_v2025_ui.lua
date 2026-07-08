----------------------------
-- Author: Elex
-- Date: 2025-05-27 Tuesday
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
local SoldierSkillCell_v2025_ui = class("SoldierSkillCell_v2025_ui")

--#ui propertys


--#function
function SoldierSkillCell_v2025_ui:create(owner, viewType, paramTable)
	local ret = SoldierSkillCell_v2025_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("SoldierSkillCell_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierSkillCell_v2025_ui:initLang()
	LabelSmoker:setText(self.m_labelStreng, "139246")
end

function SoldierSkillCell_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierSkillCell_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierSkillCell_v2025_ui:onInfoDetailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoDetailClick", pSender, event)
end

return SoldierSkillCell_v2025_ui

