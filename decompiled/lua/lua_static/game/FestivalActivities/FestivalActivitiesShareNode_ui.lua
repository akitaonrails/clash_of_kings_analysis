----------------------------
-- Author: Elex
-- Date: 2019-03-19 Tuesday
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
local FestivalActivitiesShareNode_ui = class("FestivalActivitiesShareNode_ui")

--#ui propertys


--#function
function FestivalActivitiesShareNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesShareNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesShareNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesShareNode_ui:initLang()
	LabelSmoker:setText(self.m_adLabel, "4100050")
	ButtonSmoker:setText(self.m_adBtn, "4100049")
end

function FestivalActivitiesShareNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesShareNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesShareNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function FestivalActivitiesShareNode_ui:onClickAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAd", pSender, event)
end

function FestivalActivitiesShareNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesShareNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesShareNode_ui

