----------------------------
-- Author: Elex
-- Date: 2021-01-08 Friday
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
local Honor_AchievementTaskCell_ui = class("Honor_AchievementTaskCell_ui")

--#ui propertys


--#function
function Honor_AchievementTaskCell_ui:create(owner, viewType, paramTable)
	local ret = Honor_AchievementTaskCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Honor_AchievementTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Honor_AchievementTaskCell_ui:initLang()
end

function Honor_AchievementTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Honor_AchievementTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Honor_AchievementTaskCell_ui

