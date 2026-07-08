----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local SBFEQueueCell_ui = class("SBFEQueueCell_ui")

--#ui propertys


--#function
function SBFEQueueCell_ui:create(owner, viewType, paramTable)
	local ret = SBFEQueueCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("SBFEQueueCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEQueueCell_ui:initLang()
end

function SBFEQueueCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEQueueCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEQueueCell_ui:onCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCDClick", pSender, event)
end

return SBFEQueueCell_ui

