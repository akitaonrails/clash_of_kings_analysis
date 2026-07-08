----------------------------
-- Author: Elex
-- Date: 2019-10-29 Tuesday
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
local AutoQueueFormatCell_ui = class("AutoQueueFormatCell_ui")

--#ui propertys


--#function
function AutoQueueFormatCell_ui:create(owner, viewType, paramTable)
	local ret = AutoQueueFormatCell_ui.new()
	CustomUtility:LoadUi("AutoQueueFormatCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AutoQueueFormatCell_ui:initLang()
end

function AutoQueueFormatCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AutoQueueFormatCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AutoQueueFormatCell_ui:onClickAppend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAppend", pSender, event)
end

function AutoQueueFormatCell_ui:onClickFormat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormat", pSender, event)
end

return AutoQueueFormatCell_ui

