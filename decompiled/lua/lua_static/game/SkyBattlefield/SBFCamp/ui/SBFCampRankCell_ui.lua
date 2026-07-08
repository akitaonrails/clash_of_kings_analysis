----------------------------
-- Author: Elex
-- Date: 2025-01-03 Friday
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
local SBFCampRankCell_ui = class("SBFCampRankCell_ui")

--#ui propertys


--#function
function SBFCampRankCell_ui:create(owner, viewType, paramTable)
	local ret = SBFCampRankCell_ui.new()
	CustomUtility:LoadUi("SBFCampRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampRankCell_ui:initLang()
end

function SBFCampRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFCampRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFCampRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFCampRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFCampRankCell_ui:onControlButton24(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton24", pSender, event)
end

return SBFCampRankCell_ui

