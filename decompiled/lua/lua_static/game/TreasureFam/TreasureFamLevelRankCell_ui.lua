----------------------------
-- Author: Elex
-- Date: 2018-11-26 Monday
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
local TreasureFamLevelRankCell_ui = class("TreasureFamLevelRankCell_ui")

--#ui propertys


--#function
function TreasureFamLevelRankCell_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamLevelRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TreasureFamLevelRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamLevelRankCell_ui:initLang()
	LabelSmoker:setText(self.m_timedesLabel, "4512033")
	LabelSmoker:setText(self.m_numdesLabel, "4512034")
end

function TreasureFamLevelRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamLevelRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreasureFamLevelRankCell_ui

