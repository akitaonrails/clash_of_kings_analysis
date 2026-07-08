----------------------------
-- Author: Elex
-- Date: 2024-05-22 Wednesday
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
local SBFMQueueCell_ui = class("SBFMQueueCell_ui")

--#ui propertys


--#function
function SBFMQueueCell_ui:create(owner, viewType, paramTable)
	local ret = SBFMQueueCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("SBFMQueueCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFMQueueCell_ui:initLang()
end

function SBFMQueueCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFMQueueCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFMQueueCell_ui:onCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCDClick", pSender, event)
end

return SBFMQueueCell_ui

