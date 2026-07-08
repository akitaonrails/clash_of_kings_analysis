----------------------------
-- Author: Elex
-- Date: 2020-03-06 Friday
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
local LordsTerritoryBuildUpDetailView_ui = class("LordsTerritoryBuildUpDetailView_ui")

--#ui propertys


--#function
function LordsTerritoryBuildUpDetailView_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryBuildUpDetailView_ui.new()
	CustomUtility:LoadUi("LordsTerritoryBuildUpDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LordsTerritoryBuildUpDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lblLvMax, "624543")
	LabelSmoker:setText(self.m_ResLabel, "139099")
	LabelSmoker:setText(self.m_lblUp, "9700218")
	ButtonSmoker:setText(self.m_btnUp, "151448")
end

function LordsTerritoryBuildUpDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryBuildUpDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryBuildUpDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function LordsTerritoryBuildUpDetailView_ui:onClickImmediatelyUpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickImmediatelyUpBtn", pSender, event)
end

function LordsTerritoryBuildUpDetailView_ui:onClickUpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpBtn", pSender, event)
end

function LordsTerritoryBuildUpDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.alliance.LordsTerritory.LordsTerritoryBuildUpResCell", 1, 20, "LordsTerritoryBuildUpResCell")
end

function LordsTerritoryBuildUpDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LordsTerritoryBuildUpDetailView_ui

