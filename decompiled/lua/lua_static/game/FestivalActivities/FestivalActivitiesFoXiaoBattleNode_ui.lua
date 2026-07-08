----------------------------
-- Author: Elex
-- Date: 2020-03-31 Tuesday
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
local FestivalActivitiesFoXiaoBattleNode_ui = class("FestivalActivitiesFoXiaoBattleNode_ui")

--#ui propertys


--#function
function FestivalActivitiesFoXiaoBattleNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesFoXiaoBattleNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesFoXiaoBattle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesFoXiaoBattleNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnShare, "670821")
	ButtonSmoker:setText(self.m_btnUse, "670820")
	ButtonSmoker:setText(self.m_btnAttack, "670819")
end

function FestivalActivitiesFoXiaoBattleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesFoXiaoBattleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesFoXiaoBattleNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActivitiesFoXiaoBattleNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function FestivalActivitiesFoXiaoBattleNode_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActivitiesFoXiaoBattleNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActivitiesFoXiaoBattleNode_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function FestivalActivitiesFoXiaoBattleNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesFoXiaoBattleCell", 1, 10, "FestivalActivitiesFoXiaoBattleCell")
end

function FestivalActivitiesFoXiaoBattleNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesFoXiaoBattleNode_ui

