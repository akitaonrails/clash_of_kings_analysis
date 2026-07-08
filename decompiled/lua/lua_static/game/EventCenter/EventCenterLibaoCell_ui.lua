----------------------------
-- Author: Elex
-- Date: 2020-07-14 Tuesday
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
local EventCenterLibaoCell_ui = class("EventCenterLibaoCell_ui")

--#ui propertys


--#function
function EventCenterLibaoCell_ui:create(owner, viewType, paramTable)
	local ret = EventCenterLibaoCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("EventCenterLibaoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterLibaoCell_ui:initLang()
end

function EventCenterLibaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterLibaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EventCenterLibaoCell_ui

