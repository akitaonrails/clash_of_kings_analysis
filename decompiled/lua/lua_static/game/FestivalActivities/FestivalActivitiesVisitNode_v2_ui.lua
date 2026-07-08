----------------------------
-- Author: Elex
-- Date: 2019-12-04 Wednesday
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
local FestivalActivitiesVisitNode_v2_ui = class("FestivalActivitiesVisitNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesVisitNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesVisitNode_v2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesVisitNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesVisitNode_v2_ui:initLang()
end

function FestivalActivitiesVisitNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesVisitNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesVisitNode_v2_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesVisitNode_v2_ui:onClickTipsBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipsBtn", pSender, event)
end

function FestivalActivitiesVisitNode_v2_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

function FestivalActivitiesVisitNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesVisitNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesVisitNode_v2_ui

