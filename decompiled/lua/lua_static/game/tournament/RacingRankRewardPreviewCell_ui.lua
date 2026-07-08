----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local RacingRankRewardPreviewCell_ui = class("RacingRankRewardPreviewCell_ui")

--#ui propertys


--#function
function RacingRankRewardPreviewCell_ui:create(owner, viewType, paramTable)
	local ret = RacingRankRewardPreviewCell_ui.new()
	CustomUtility:LoadUi("RacingRankRewardPreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function RacingRankRewardPreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingRankRewardPreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingRankRewardPreviewCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RaceRewardIcon", cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 4, "RaceRewardIcon")
end

function RacingRankRewardPreviewCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end


return RacingRankRewardPreviewCell_ui

