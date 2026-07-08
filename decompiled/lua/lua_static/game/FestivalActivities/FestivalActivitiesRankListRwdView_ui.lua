----------------------------
-- Author: Elex
-- Date: 2019-04-18 Thursday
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
local FestivalActivitiesRankListRwdView_ui = class("FestivalActivitiesRankListRwdView_ui")

--#ui propertys


--#function
function FestivalActivitiesRankListRwdView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRankListRwdView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRankListRwdView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRankListRwdView_ui:initLang()
end

function FestivalActivitiesRankListRwdView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRankListRwdView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRankListRwdView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRankListRwdCell", 1, 3, "FestivalActivitiesRankListRwdCell")
end

function FestivalActivitiesRankListRwdView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRankListRwdView_ui

