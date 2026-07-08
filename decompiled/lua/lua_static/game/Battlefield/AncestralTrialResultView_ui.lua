----------------------------
-- Author: Elex
-- Date: 2021-01-05 Tuesday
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
local AncestralTrialResultView_ui = class("AncestralTrialResultView_ui")

--#ui propertys


--#function
function AncestralTrialResultView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialResultView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralResult.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralTrialResultView_ui:initLang()
end

function AncestralTrialResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialResultView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AncestralTrialResultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewReward0", "game.Battlefield.AncestralTrialResultCell", 0, 5, "BattlefieldAncestralResultCell")
	TableViewSmoker:createView(self, "m_teamListView", "game.Battlefield.AncestralTrialTeamCell2", 1, 4, "BattlefieldAncestralTeamCell2")
	TableViewSmoker:createView(self, "m_tableViewReward1", "game.Battlefield.AncestralTrialResultCell", 0, 5, "BattlefieldAncestralResultCell")
end

function AncestralTrialResultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralTrialResultView_ui

