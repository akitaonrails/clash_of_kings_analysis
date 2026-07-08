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
local MonthDragonBlessView_ui = class("MonthDragonBlessView_ui")

--#ui propertys


--#function
function MonthDragonBlessView_ui:create(owner, viewType, paramTable)
	local ret = MonthDragonBlessView_ui.new()
	CustomUtility:LoadUi("MonthDragonBless.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function MonthDragonBlessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthDragonBlessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthDragonBlessView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end


return MonthDragonBlessView_ui

