----------------------------
-- Author: Elex
-- Date: 2019-05-23 Thursday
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
local FestivalActivitiesRankRwdsNode_v2_ui = class("FestivalActivitiesRankRwdsNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRankRwdsNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRankRwdsNode_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRankRwdsNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRankRwdsNode_v2_ui:initLang()
	LabelSmoker:setText(self.m_timeLabel, "4249821")
	LabelSmoker:setText(self.m_lbTip, "9401202")
end

function FestivalActivitiesRankRwdsNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRankRwdsNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRankRwdsNode_v2_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FestivalActivitiesRankRwdsNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActivitiesRankRwdsCell", 1, 5, "FestivalActivitiesRankRwdsCell_v2")
end

function FestivalActivitiesRankRwdsNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRankRwdsNode_v2_ui

