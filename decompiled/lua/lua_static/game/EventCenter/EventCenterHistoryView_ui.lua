----------------------------
-- Author: Elex
-- Date: 2020-07-10 Friday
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
local EventCenterHistoryView_ui = class("EventCenterHistoryView_ui")

--#ui propertys


--#function
function EventCenterHistoryView_ui:create(owner, viewType, paramTable)
	local ret = EventCenterHistoryView_ui.new()
	CustomUtility:LoadUi("EventCenterHistoryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterHistoryView_ui:initLang()
end

function EventCenterHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EventCenterHistoryView_ui

