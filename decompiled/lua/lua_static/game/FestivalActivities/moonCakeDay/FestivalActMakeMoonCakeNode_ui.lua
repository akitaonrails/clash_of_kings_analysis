----------------------------
-- Author: Elex
-- Date: 2019-09-26 Thursday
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
local FestivalActMakeMoonCakeNode_ui = class("FestivalActMakeMoonCakeNode_ui")

--#ui propertys


--#function
function FestivalActMakeMoonCakeNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeMoonCakeNode_ui.new()
	CustomUtility:LoadUi("FestivalActMakeMoonCakeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActMakeMoonCakeNode_ui:initLang()
	LabelSmoker:setText(self.m_tips, "650492")
	ButtonSmoker:setText(self.m_btnTrade, "670016")
end

function FestivalActMakeMoonCakeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeMoonCakeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeMoonCakeNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActMakeMoonCakeNode_ui:onClickTradeHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTradeHall", pSender, event)
end

function FestivalActMakeMoonCakeNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCell", 0, 3, "FestivalActMakeMoonCakeCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActMakeMoonCakeNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActMakeMoonCakeNode_ui

