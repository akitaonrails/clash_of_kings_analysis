----------------------------
-- Author: Elex
-- Date: 2026-03-23 Monday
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
local FlyCBuildView_ui = class("FlyCBuildView_ui")

--#ui propertys


--#function
function FlyCBuildView_ui:create(owner, viewType, paramTable)
	local ret = FlyCBuildView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FlyCBuildView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlyCBuildView_ui:initLang()
end

function FlyCBuildView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlyCBuildView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FlyCBuildView_ui

