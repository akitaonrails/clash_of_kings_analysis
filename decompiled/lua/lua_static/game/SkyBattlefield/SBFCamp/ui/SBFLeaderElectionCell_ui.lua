----------------------------
-- Author: Elex
-- Date: 2024-05-07 Tuesday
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
local SBFLeaderElectionCell_ui = class("SBFLeaderElectionCell_ui")

--#ui propertys


--#function
function SBFLeaderElectionCell_ui:create(owner, viewType, paramTable)
	local ret = SBFLeaderElectionCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFLeaderElectionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFLeaderElectionCell_ui:initLang()
end

function SBFLeaderElectionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFLeaderElectionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFLeaderElectionCell_ui:onVoteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onVoteClick", pSender, event)
end

return SBFLeaderElectionCell_ui

