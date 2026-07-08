----------------------------
-- Author: Elex
-- Date: 2020-07-10 Friday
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
local StatisticsView_ui = class("StatisticsView_ui")

--#ui propertys


--#function
function StatisticsView_ui:create(owner, viewType, paramTable)
	local ret = StatisticsView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(506, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftStatisticsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StatisticsView_ui:initLang()
	LabelSmoker:setText(self.m_introTitle, "140072")
	LabelSmoker:setText(self.m_titleTxt, "5200278")
	ButtonSmoker:setText(self.m_tab1, "140062")
	ButtonSmoker:setText(self.m_tab4, "140072")
	ButtonSmoker:setText(self.m_leaveBtn, "140061")
end

function StatisticsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StatisticsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StatisticsView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function StatisticsView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function StatisticsView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function StatisticsView_ui:onClickTab4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab4", pSender, event)
end

function StatisticsView_ui:onClickLeave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeave", pSender, event)
end

function StatisticsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.battle.StatisticsCell", 1, 8, "WorldCraftStatisticsCell")
end

function StatisticsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StatisticsView_ui

