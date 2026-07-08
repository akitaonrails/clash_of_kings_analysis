----------------------------
-- Author: Elex
-- Date: 2019-09-04 Wednesday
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
local KingBiographySkillTextCell_ui = class("KingBiographySkillTextCell_ui")

--#ui propertys


--#function
function KingBiographySkillTextCell_ui:create(owner, viewType, paramTable)
	local ret = KingBiographySkillTextCell_ui.new()
	CustomUtility:LoadUi("KingBiographySkillTextCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingBiographySkillTextCell_ui:initLang()
end

function KingBiographySkillTextCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographySkillTextCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingBiographySkillTextCell_ui

