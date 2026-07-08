----------------------------
-- Author: Elex
-- Date: 2020-05-28 Thursday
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
local CiviMiracleDefenceRewardView_ui = class("CiviMiracleDefenceRewardView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceRewardView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceRewardView_ui.new()
	CustomUtility:LoadUi("CiviMiracleDefenceRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CiviMiracleDefenceRewardView_ui:initLang()
end

function CiviMiracleDefenceRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceRewardCell", 1, 10, "CiviMiracleDefenceRewardCell")
end

function CiviMiracleDefenceRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CiviMiracleDefenceRewardView_ui

