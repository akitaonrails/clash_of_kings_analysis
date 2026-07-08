----------------------------
-- Author: Elex
-- Date: 2020-05-09 Saturday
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
local integrateTeamHuntCell_ui = class("integrateTeamHuntCell_ui")

--#ui propertys


--#function
function integrateTeamHuntCell_ui:create(owner, viewType, paramTable)
	local ret = integrateTeamHuntCell_ui.new()
	CustomUtility:LoadUi("integrateTeamHuntCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateTeamHuntCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGo, "106228")
	ButtonSmoker:setText(self.m_btnReward, "101313")
end

function integrateTeamHuntCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateTeamHuntCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateTeamHuntCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function integrateTeamHuntCell_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function integrateTeamHuntCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.battlepass6.BattlePassTaskRewardCell", 0, 6, "BattlePassTaskRewardCell")
end

function integrateTeamHuntCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateTeamHuntCell_ui

