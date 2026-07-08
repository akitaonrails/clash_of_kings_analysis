----------------------------
-- Author: Elex
-- Date: 2020-05-15 Friday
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
local FestivalActivitiesRomanceInSkyNode_ui = class("FestivalActivitiesRomanceInSkyNode_ui")

--#ui propertys


--#function
function FestivalActivitiesRomanceInSkyNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRomanceInSkyNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRomanceInSky.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRomanceInSkyNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnUse, "106228")
	ButtonSmoker:setText(self.m_btnAttack, "670819")
end

function FestivalActivitiesRomanceInSkyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRomanceInSkyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRomanceInSkyNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActivitiesRomanceInSkyNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActivitiesRomanceInSkyNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActivitiesRomanceInSkyNode_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function FestivalActivitiesRomanceInSkyNode_ui:onClickItemAward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemAward", pSender, event)
end

function FestivalActivitiesRomanceInSkyNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesFoXiaoBattleCell", 1, 10, "FestivalActivitiesFoXiaoBattleCell")
end

function FestivalActivitiesRomanceInSkyNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRomanceInSkyNode_ui

