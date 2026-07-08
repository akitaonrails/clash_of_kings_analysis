----------------------------
-- Author: Elex
-- Date: 2019-01-15 Tuesday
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
local FestivalActivitiesBattlePassNode_ui = class("FestivalActivitiesBattlePassNode_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassNode_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesBattlePassNode_ui:initLang()
end

function FestivalActivitiesBattlePassNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActivitiesBattlePassNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActivitiesBattlePassNode_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function FestivalActivitiesBattlePassNode_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function FestivalActivitiesBattlePassNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesBattlePassCell", 1, 5, "FestivalActivitiesBattlePassCell")
end

function FestivalActivitiesBattlePassNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesBattlePassNode_ui

