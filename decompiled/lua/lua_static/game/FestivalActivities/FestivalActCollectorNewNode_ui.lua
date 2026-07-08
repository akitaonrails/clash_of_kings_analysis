----------------------------
-- Author: Elex
-- Date: 2022-07-21 Thursday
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
local FestivalActCollectorNewNode_ui = class("FestivalActCollectorNewNode_ui")

--#ui propertys


--#function
function FestivalActCollectorNewNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCollectorNewNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActCollectorNewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActCollectorNewNode_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "107502")
end

function FestivalActCollectorNewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCollectorNewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCollectorNewNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNewNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNewNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNewNode_ui:onClickCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCard", pSender, event)
end

function FestivalActCollectorNewNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FestivalActCollectorNewNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActCollectorNewNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActCollectorNewNode_ui

