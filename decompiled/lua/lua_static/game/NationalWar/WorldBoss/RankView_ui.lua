----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local RankView_ui = class("RankView_ui")

--#ui propertys


--#function
function RankView_ui:create(owner, viewType, paramTable)
	local ret = RankView_ui.new()
	CustomUtility:LoadUi("WorldBossRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RankView_ui:initLang()
end

function RankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.NationalWar.WorldBoss.RankCell", 1, 5, "WorldBossRankCell")
end

function RankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RankView_ui

