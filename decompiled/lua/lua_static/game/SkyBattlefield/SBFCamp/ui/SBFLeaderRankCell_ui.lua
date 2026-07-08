----------------------------
-- Author: Elex
-- Date: 2024-02-01 Thursday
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
local SBFLeaderRankCell_ui = class("SBFLeaderRankCell_ui")

--#ui propertys


--#function
function SBFLeaderRankCell_ui:create(owner, viewType, paramTable)
	local ret = SBFLeaderRankCell_ui.new()
	CustomUtility:LoadUi("SBFScienceUpLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFLeaderRankCell_ui:initLang()
end

function SBFLeaderRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFLeaderRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFLeaderRankCell_ui:onUpLevelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpLevelClick", pSender, event)
end

return SBFLeaderRankCell_ui

