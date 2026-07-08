----------------------------
-- Author: Elex
-- Date: 2020-06-23 Tuesday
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
local KnightTaskCell_ui = class("KnightTaskCell_ui")

--#ui propertys


--#function
function KnightTaskCell_ui:create(owner, viewType, paramTable)
	local ret = KnightTaskCell_ui.new()
	CustomUtility:LoadUi("KnightTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightTaskCell_ui:initLang()
	ButtonSmoker:setText(self.m_gotoBtn, "176037")
end

function KnightTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightTaskCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function KnightTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function KnightTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function KnightTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightTaskCell_ui

