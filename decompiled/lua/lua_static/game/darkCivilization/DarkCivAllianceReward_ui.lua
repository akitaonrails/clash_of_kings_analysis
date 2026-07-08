----------------------------
-- Author: Elex
-- Date: 2020-01-16 Thursday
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
local DarkCivAllianceReward_ui = class("DarkCivAllianceReward_ui")

--#ui propertys


--#function
function DarkCivAllianceReward_ui:create(owner, viewType, paramTable)
	local ret = DarkCivAllianceReward_ui.new()
	CustomUtility:LoadUi("DarkCivAllianceReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DarkCivAllianceReward_ui:initLang()
	LabelSmoker:setText(self.m_tagLabel, "9711733")
end

function DarkCivAllianceReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivAllianceReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivAllianceReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableReward", "game.darkCivilization.DarkCivGainCell", 1, 4, "DarkCivGainCell")
	TableViewSmoker:createView(self, "m_rewardsTableView", "game.darkCivilization.DarkCivRewardCell", 1, 2, "DarkCivRewardCell")
end

function DarkCivAllianceReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DarkCivAllianceReward_ui

