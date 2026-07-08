----------------------------
-- Author: Elex
-- Date: 2019-01-03 Thursday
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
local ChineseNewYearShareNode_ui = class("ChineseNewYearShareNode_ui")

--#ui propertys


--#function
function ChineseNewYearShareNode_ui:create(owner, viewType, paramTable)
	local ret = ChineseNewYearShareNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChineseNewYearShareNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChineseNewYearShareNode_ui:initLang()
end

function ChineseNewYearShareNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChineseNewYearShareNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChineseNewYearShareNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function ChineseNewYearShareNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function ChineseNewYearShareNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChineseNewYearShareNode_ui

