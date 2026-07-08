----------------------------
-- Author: Elex
-- Date: 2026-05-06 Wednesday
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
local AchievementTaskTitleCell_ui = class("AchievementTaskTitleCell_ui")

--#ui propertys


--#function
function AchievementTaskTitleCell_ui:create(owner, viewType, paramTable)
	local ret = AchievementTaskTitleCell_ui.new()
	CustomUtility:LoadUi("AchievementTaskTitleCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AchievementTaskTitleCell_ui:initLang()
end

function AchievementTaskTitleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AchievementTaskTitleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AchievementTaskTitleCell_ui

