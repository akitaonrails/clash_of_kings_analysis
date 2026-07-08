----------------------------
-- Author: Elex
-- Date: 2018-07-25 Wednesday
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
local CiviMiracleSkillCell_ui = class("CiviMiracleSkillCell_ui")

--#ui propertys


--#function
function CiviMiracleSkillCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleSkillCell_ui.new()
	CustomUtility:LoadUi("CiviMiracleSkillCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleSkillCell_ui:initLang()
end

function CiviMiracleSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleSkillCell_ui

