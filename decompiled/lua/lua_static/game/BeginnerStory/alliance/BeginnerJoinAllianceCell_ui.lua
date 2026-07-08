----------------------------
-- Author: Elex
-- Date: 2023-07-13 Thursday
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
local BeginnerJoinAllianceCell_ui = class("BeginnerJoinAllianceCell_ui")

--#ui propertys


--#function
function BeginnerJoinAllianceCell_ui:create(owner, viewType, paramTable)
	local ret = BeginnerJoinAllianceCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("BeginnerJoinAlliaceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BeginnerJoinAllianceCell_ui:initLang()
end

function BeginnerJoinAllianceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerJoinAllianceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BeginnerJoinAllianceCell_ui:onRevokeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRevokeClick", pSender, event)
end

function BeginnerJoinAllianceCell_ui:onApplyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApplyClick", pSender, event)
end

function BeginnerJoinAllianceCell_ui:onJoinClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJoinClick", pSender, event)
end

return BeginnerJoinAllianceCell_ui

