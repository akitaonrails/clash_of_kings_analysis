----------------------------
-- Author: Elex
-- Date: 2019-06-26 Wednesday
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
local DragonWeekReward_ui = class("DragonWeekReward_ui")

--#ui propertys


--#function
function DragonWeekReward_ui:create(owner, viewType, paramTable)
	local ret = DragonWeekReward_ui.new()
	CustomUtility:LoadUi("DragonWeekReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWeekReward_ui:initLang()
end

function DragonWeekReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWeekReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWeekReward_ui

