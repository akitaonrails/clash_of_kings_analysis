----------------------------
-- Author: Elex
-- Date: 2018-12-29 Saturday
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
local MagicSkillUpLevelCell_ui = class("MagicSkillUpLevelCell_ui")

--#ui propertys


--#function
function MagicSkillUpLevelCell_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillUpLevelCell_ui.new()
	CustomUtility:LoadUi("MagicSkillUpLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicSkillUpLevelCell_ui:initLang()
end

function MagicSkillUpLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillUpLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MagicSkillUpLevelCell_ui

