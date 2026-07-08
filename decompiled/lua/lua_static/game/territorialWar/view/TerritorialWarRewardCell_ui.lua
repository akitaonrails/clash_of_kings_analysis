----------------------------
-- Author: Elex
-- Date: 2023-01-11 Wednesday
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
local TerritorialWarRewardCell_ui = class("TerritorialWarRewardCell_ui")

--#ui propertys


--#function
function TerritorialWarRewardCell_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerritorialWarRewardCell_ui:initLang()
end

function TerritorialWarRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarRewardCell_ui:onOpenStatusBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenStatusBtnClick", pSender, event)
end

function TerritorialWarRewardCell_ui:onCloseStatusBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseStatusBtnClick", pSender, event)
end

function TerritorialWarRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_loseRewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_victoryRewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function TerritorialWarRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerritorialWarRewardCell_ui

