----------------------------
-- Author: Elex
-- Date: 2025-10-20 Monday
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
local DBTWQueueCell_ui = class("DBTWQueueCell_ui")

--#ui propertys


--#function
function DBTWQueueCell_ui:create(owner, viewType, paramTable)
	local ret = DBTWQueueCell_ui.new()
	CustomUtility:LoadUi("DBTWQueueCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTWQueueCell_ui:initLang()
end

function DBTWQueueCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTWQueueCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTWQueueCell_ui:onCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCDClick", pSender, event)
end

return DBTWQueueCell_ui

