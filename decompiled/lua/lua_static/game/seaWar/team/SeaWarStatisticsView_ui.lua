----------------------------
-- Author: Elex
-- Date: 2022-07-21 Thursday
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
local SeaWarStatisticsView_ui = class("SeaWarStatisticsView_ui")

--#ui propertys


--#function
function SeaWarStatisticsView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarStatisticsView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarStatisticsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaWarStatisticsView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "80000250")
	ButtonSmoker:setText(self.m_btnPoint, "80000274")
end

function SeaWarStatisticsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarStatisticsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarStatisticsView_ui:onClickKingBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKingBuff", pSender, event)
end

function SeaWarStatisticsView_ui:onClickBtnPoint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPoint", pSender, event)
end

function SeaWarStatisticsView_ui:onClickHelpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpBtn", pSender, event)
end

function SeaWarStatisticsView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function SeaWarStatisticsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tvContent", "game.seaWar.team.SeaWarStatisticsCell", 1, 10, "SeaWarStatisticsCell")
	TableViewSmoker:createView(self, "m_tvTab", "game.seaWar.team.SeaWarChooseIslandNode", 0, 10, "SeaWarChooseIslandNode")
end

function SeaWarStatisticsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaWarStatisticsView_ui

