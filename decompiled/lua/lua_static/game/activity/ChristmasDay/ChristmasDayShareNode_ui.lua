----------------------------
-- Author: Elex
-- Date: 2018-11-27 Tuesday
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
local ChristmasDayShareNode_ui = class("ChristmasDayShareNode_ui")

--#ui propertys


--#function
function ChristmasDayShareNode_ui:create(owner, viewType, paramTable)
	local ret = ChristmasDayShareNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasDayShareNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasDayShareNode_ui:initLang()
end

function ChristmasDayShareNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasDayShareNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasDayShareNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function ChristmasDayShareNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function ChristmasDayShareNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasDayShareNode_ui

