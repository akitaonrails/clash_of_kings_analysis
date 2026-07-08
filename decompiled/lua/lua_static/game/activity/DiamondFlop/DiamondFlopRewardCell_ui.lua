----------------------------
-- Author: Elex
-- Date: 2021-03-15 Monday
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
local DiamondFlopRewardCell_ui = class("DiamondFlopRewardCell_ui")

--#ui propertys


--#function
function DiamondFlopRewardCell_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopRewardCell_ui.new()
	CustomUtility:LoadUi("DiamondFlopRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DiamondFlopRewardCell_ui:initLang()
end

function DiamondFlopRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DiamondFlopRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
end

function DiamondFlopRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DiamondFlopRewardCell_ui

