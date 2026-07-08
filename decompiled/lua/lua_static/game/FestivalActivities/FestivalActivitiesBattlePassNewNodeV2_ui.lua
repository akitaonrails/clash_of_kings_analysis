----------------------------
-- Author: Elex
-- Date: 2023-10-12 Thursday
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
local FestivalActivitiesBattlePassNewNodeV2_ui = class("FestivalActivitiesBattlePassNewNodeV2_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassNewNodeV2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassNewNodeV2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassNewNodeV2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesBattlePassNewNodeV2_ui:initLang()
	LabelSmoker:setText(self.m_unlockLabel, "5000013")
	LabelSmoker:setText(self.m_lbUnlovk, "164205")
	LabelSmoker:setText(self.m_donateLabel, "52246968")
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:onClickMaxLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMaxLevel", pSender, event)
end

function FestivalActivitiesBattlePassNewNodeV2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesBattlePassNewCellV2", 1, 5, "FestivalActivitiesBattlePassNewCellV2")
end

function FestivalActivitiesBattlePassNewNodeV2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesBattlePassNewNodeV2_ui

