----------------------------
-- Author: Elex
-- Date: 2019-08-27 Tuesday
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
local RankRewardView_ui = class("RankRewardView_ui")

--#ui propertys


--#function
function RankRewardView_ui:create(owner, viewType, paramTable)
	local ret = RankRewardView_ui.new()
	CustomUtility:LoadUi("WorldBossRankRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RankRewardView_ui:initLang()
end

function RankRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankRewardView_ui:onClickPerson(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPerson", pSender, event)
end

function RankRewardView_ui:onClickAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAlliance", pSender, event)
end

function RankRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.NationalWar.WorldBoss.RankRewardCell", 1, 4, "WorldBossRankRewardCell")
end

function RankRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RankRewardView_ui

