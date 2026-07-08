----------------------------
-- Author: Elex
-- Date: 2023-11-20 Monday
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
local PVEBuildTaskView_ui = class("PVEBuildTaskView_ui")

--#ui propertys


--#function
function PVEBuildTaskView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildTaskView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuildTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildTaskView_ui:initLang()
end

function PVEBuildTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildTaskView_ui:onClickGetTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetTask", pSender, event)
end

return PVEBuildTaskView_ui

