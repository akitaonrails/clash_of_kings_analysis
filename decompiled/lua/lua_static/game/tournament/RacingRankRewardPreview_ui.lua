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
local RacingRankRewardPreview_ui = class("RacingRankRewardPreview_ui")

--#ui propertys


--#function
function RacingRankRewardPreview_ui:create(owner, viewType, paramTable)
	local ret = RacingRankRewardPreview_ui.new()
	CustomUtility:LoadUi("RacingRankRewardPreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function RacingRankRewardPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingRankRewardPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingRankRewardPreview_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RacingRankRewardPreviewCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "RacingRankRewardPreviewCell")
end

function RacingRankRewardPreview_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RacingRankRewardPreview_ui

