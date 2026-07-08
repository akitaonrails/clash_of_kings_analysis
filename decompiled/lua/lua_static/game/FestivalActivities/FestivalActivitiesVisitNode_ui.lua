----------------------------
-- Author: Elex
-- Date: 2018-11-05 Monday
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
local FestivalActivitiesVisitNode_ui = class("FestivalActivitiesVisitNode_ui")

--#ui propertys


--#function
function FestivalActivitiesVisitNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesVisitNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesVisitNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesVisitNode_ui:initLang()
end

function FestivalActivitiesVisitNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesVisitNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesVisitNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesVisitNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesVisitNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesVisitNode_ui

