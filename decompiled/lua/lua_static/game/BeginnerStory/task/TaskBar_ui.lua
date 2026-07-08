----------------------------
-- Author: Elex
-- Date: 2023-09-28 Thursday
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
local TaskBar_ui = class("TaskBar_ui")

--#ui propertys


--#function
function TaskBar_ui:create(owner, viewType, paramTable)
	local ret = TaskBar_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("TaskBar.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TaskBar_ui:initLang()
end

function TaskBar_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TaskBar_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TaskBar_ui:OnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClick", pSender, event)
end

return TaskBar_ui

