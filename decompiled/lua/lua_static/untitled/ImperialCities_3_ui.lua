----------------------------
-- Author: Elex
-- Date: 2026-04-13 Monday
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
local ImperialCities_3_ui = class("ImperialCities_3_ui")

--#ui propertys


--#function
function ImperialCities_3_ui:create(owner, viewType, paramTable)
	local ret = ImperialCities_3_ui.new()
	CustomUtility:DoRes(1001, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(27, true)
	CustomUtility:DoRes(35, true)
	CustomUtility:LoadUi("ImperialCities_3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ImperialCities_3_ui:initLang()
end

function ImperialCities_3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ImperialCities_3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ImperialCities_3_ui

