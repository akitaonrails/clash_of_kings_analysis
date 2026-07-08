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
local RaceInterduce_ui = class("RaceInterduce_ui")

--#ui propertys


--#function
function RaceInterduce_ui:create(owner, viewType, paramTable)
	local ret = RaceInterduce_ui.new()
	CustomUtility:LoadUi("RaceInterduce.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function RaceInterduce_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceInterduce_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end


return RaceInterduce_ui

