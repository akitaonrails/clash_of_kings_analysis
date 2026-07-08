----------------------------
-- Author: Elex
-- Date: 2020-03-03 Tuesday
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
local FestivalActVisiteSiteRewardCell_ui = class("FestivalActVisiteSiteRewardCell_ui")

--#ui propertys


--#function
function FestivalActVisiteSiteRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActVisiteSiteRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalActVisiteSiteRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActVisiteSiteRewardCell_ui:initLang()
end

function FestivalActVisiteSiteRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActVisiteSiteRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActVisiteSiteRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function FestivalActVisiteSiteRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActVisiteSiteRewardCell_ui

