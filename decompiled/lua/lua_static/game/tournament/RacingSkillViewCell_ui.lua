----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local RacingSkillViewCell_ui = class("RacingSkillViewCell_ui")

--#ui propertys


--#function
function RacingSkillViewCell_ui:create(owner, viewType, paramTable)
	local ret = RacingSkillViewCell_ui.new()
	CustomUtility:LoadUi("RacingSkillViewCell.ccbi", ret, owner, false, viewType, paramTable)
	-- NodeSmoker:registerNodeEvent(ret)
	return ret
end

function RacingSkillViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingSkillViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end


return RacingSkillViewCell_ui

