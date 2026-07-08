----------------------------
-- Author: Elex
-- Date: 2026-04-24 Friday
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
local AchievementTaskView_ui = class("AchievementTaskView_ui")

--#ui propertys


--#function
function AchievementTaskView_ui:create(owner, viewType, paramTable)
	local ret = AchievementTaskView_ui.new()
	CustomUtility:LoadUi("AchievementTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AchievementTaskView_ui:initLang()
end

function AchievementTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AchievementTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AchievementTaskView_ui

