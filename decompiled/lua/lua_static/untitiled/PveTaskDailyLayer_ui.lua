----------------------------
-- Author: Elex
-- Date: 2023-12-11 Monday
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
local PveTaskDailyLayer_ui = class("PveTaskDailyLayer_ui")

--#ui propertys


--#function
function PveTaskDailyLayer_ui:create(owner, viewType, paramTable)
	local ret = PveTaskDailyLayer_ui.new()
	CustomUtility:LoadUi("PveTaskDailyLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskDailyLayer_ui:initLang()
end

function PveTaskDailyLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskDailyLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskDailyLayer_ui:onControlButton23(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton23", pSender, event)
end

return PveTaskDailyLayer_ui

