----------------------------
-- Author: Elex
-- Date: 2024-07-25 Thursday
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
local SBFLeaderElectionView_ui = class("SBFLeaderElectionView_ui")

--#ui propertys


--#function
function SBFLeaderElectionView_ui:create(owner, viewType, paramTable)
	local ret = SBFLeaderElectionView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFLeaderElectionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFLeaderElectionView_ui:initLang()
end

function SBFLeaderElectionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFLeaderElectionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFLeaderElectionView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFLeaderElectionView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFLeaderElectionView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFLeaderElectionView_ui:onTaskClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTaskClick", pSender, event)
end

function SBFLeaderElectionView_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

function SBFLeaderElectionView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

return SBFLeaderElectionView_ui

