----------------------------
-- Author: Elex
-- Date: 2019-04-25 Thursday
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
local DragonTowerRewardsCell2_ui = class("DragonTowerRewardsCell2_ui")

--#ui propertys


--#function
function DragonTowerRewardsCell2_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerRewardsCell2_ui.new()
	CustomUtility:LoadUi("DragonTowerRewardsCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonTowerRewardsCell2_ui:initLang()
end

function DragonTowerRewardsCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerRewardsCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTowerRewardsCell2_ui:initTableView()
	TableViewSmoker:createView(self, "m_easyTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
	TableViewSmoker:createView(self, "m_mediumTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
	TableViewSmoker:createView(self, "m_hardTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
	TableViewSmoker:createView(self, "m_speEasyTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
	TableViewSmoker:createView(self, "m_speMediumTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
	TableViewSmoker:createView(self, "m_speHardTableView", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "DragonTowerRewardIcon")
end

function DragonTowerRewardsCell2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonTowerRewardsCell2_ui

