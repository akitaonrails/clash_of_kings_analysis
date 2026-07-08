----------------------------
-- Author: Elex
-- Date: 2020-11-25 Wednesday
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
local FestivalActDragonRewardCell_ui = class("FestivalActDragonRewardCell_ui")

--#ui propertys


--#function
function FestivalActDragonRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDragonRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalActDragonRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActDragonRewardCell_ui:initLang()
end

function FestivalActDragonRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDragonRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDragonRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActDragonRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActDragonRewardCell_ui

