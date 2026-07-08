----------------------------
-- Author: Elex
-- Date: 2023-08-31 Thursday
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
local BeginnerBuildQueueView_ui = class("BeginnerBuildQueueView_ui")

--#ui propertys


--#function
function BeginnerBuildQueueView_ui:create(owner, viewType, paramTable)
	local ret = BeginnerBuildQueueView_ui.new()
	CustomUtility:LoadUi("BeginnerBuildQueueView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BeginnerBuildQueueView_ui:initLang()
end

function BeginnerBuildQueueView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerBuildQueueView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BeginnerBuildQueueView_ui

