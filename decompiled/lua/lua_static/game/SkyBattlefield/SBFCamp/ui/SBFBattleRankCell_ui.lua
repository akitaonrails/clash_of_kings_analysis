----------------------------
-- Author: Elex
-- Date: 2024-03-04 Monday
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
local SBFBattleRankCell_ui = class("SBFBattleRankCell_ui")

--#ui propertys


--#function
function SBFBattleRankCell_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleRankCell_ui.new()
	CustomUtility:LoadUi("SBFSkyBattleRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleRankCell_ui:initLang()
end

function SBFBattleRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFBattleRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFBattleRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFBattleRankCell_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return SBFBattleRankCell_ui

