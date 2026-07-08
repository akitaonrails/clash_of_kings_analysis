----------------------------
-- Author: Elex
-- Date: 2020-09-09 Wednesday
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
local FestivalActAllianceRecallRedPNode_ui = class("FestivalActAllianceRecallRedPNode_ui")

--#ui propertys


--#function
function FestivalActAllianceRecallRedPNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActAllianceRecallRedPNode_ui.new()
	CustomUtility:LoadUi("FestivalActAllianceRecallRedPNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActAllianceRecallRedPNode_ui:initLang()
end

function FestivalActAllianceRecallRedPNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActAllianceRecallRedPNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActAllianceRecallRedPNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActAllianceRecallRedPNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActAllianceRecallRedPNode_ui

