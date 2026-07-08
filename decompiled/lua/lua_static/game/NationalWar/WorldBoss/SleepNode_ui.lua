----------------------------
-- Author: Elex
-- Date: 2019-07-23 Tuesday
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
local SleepNode_ui = class("SleepNode_ui")

--#ui propertys


--#function
function SleepNode_ui:create(owner, viewType, paramTable)
	local ret = SleepNode_ui.new()
	CustomUtility:LoadUi("WorldBossSleepNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SleepNode_ui:initLang()
end

function SleepNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SleepNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SleepNode_ui

