----------------------------
-- Author: Elex
-- Date: 2022-06-30 Thursday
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
local KingdomMilepostTaskRewardRankCell_ui = class("KingdomMilepostTaskRewardRankCell_ui")

--#ui propertys


--#function
function KingdomMilepostTaskRewardRankCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostTaskRewardRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostTaskRewardRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostTaskRewardRankCell_ui:initLang()
end

function KingdomMilepostTaskRewardRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostTaskRewardRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostTaskRewardRankCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function KingdomMilepostTaskRewardRankCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostTaskRewardRankCell_ui

