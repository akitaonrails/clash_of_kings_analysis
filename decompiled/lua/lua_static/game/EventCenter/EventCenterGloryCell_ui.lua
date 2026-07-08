----------------------------
-- Author: Elex
-- Date: 2020-07-09 Thursday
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
local EventCenterGloryCell_ui = class("EventCenterGloryCell_ui")

--#ui propertys


--#function
function EventCenterGloryCell_ui:create(owner, viewType, paramTable)
	local ret = EventCenterGloryCell_ui.new()
	CustomUtility:LoadUi("EventCenterGloryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterGloryCell_ui:initLang()
end

function EventCenterGloryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterGloryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EventCenterGloryCell_ui:onClickGlory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlory", pSender, event)
end

return EventCenterGloryCell_ui

