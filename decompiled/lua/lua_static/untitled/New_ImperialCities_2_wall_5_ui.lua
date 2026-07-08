----------------------------
-- Author: Elex
-- Date: 2025-12-29 Monday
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
local New_ImperialCities_2_wall_5_ui = class("New_ImperialCities_2_wall_5_ui")

--#ui propertys


--#function
function New_ImperialCities_2_wall_5_ui:create(owner, viewType, paramTable)
	local ret = New_ImperialCities_2_wall_5_ui.new()
	CustomUtility:DoRes(28, true)
	CustomUtility:LoadUi("New_ImperialCities_2_wall_5.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function New_ImperialCities_2_wall_5_ui:initLang()
end

function New_ImperialCities_2_wall_5_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function New_ImperialCities_2_wall_5_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return New_ImperialCities_2_wall_5_ui

