----------------------------
-- Author: Elex
-- Date: 2021-06-17 Thursday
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
local EventCenterHistoryCell_ui = class("EventCenterHistoryCell_ui")

--#ui propertys


--#function
function EventCenterHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = EventCenterHistoryCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EventCenterHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterHistoryCell_ui:initLang()
end

function EventCenterHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EventCenterHistoryCell_ui:onClickCellBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCellBtn", pSender, event)
end

return EventCenterHistoryCell_ui

