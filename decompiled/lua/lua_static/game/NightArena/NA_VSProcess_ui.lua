----------------------------
-- Author: Elex
-- Date: 2022-01-19 Wednesday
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
local NA_VSProcess_ui = class("NA_VSProcess_ui")

--#ui propertys


--#function
function NA_VSProcess_ui:create(owner, viewType, paramTable)
	local ret = NA_VSProcess_ui.new()
	CustomUtility:LoadUi("NA_VSProcess.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_VSProcess_ui:initLang()
end

function NA_VSProcess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_VSProcess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NA_VSProcess_ui

