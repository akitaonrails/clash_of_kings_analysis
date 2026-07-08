----------------------------
-- Author: Elex
-- Date: 2020-11-10 Tuesday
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
local FestivalActCollectorNode_ui = class("FestivalActCollectorNode_ui")

--#ui propertys


--#function
function FestivalActCollectorNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCollectorNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActCollectorNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActCollectorNode_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "107502")
end

function FestivalActCollectorNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCollectorNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCollectorNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FestivalActCollectorNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActCollectorNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActCollectorNode_ui

