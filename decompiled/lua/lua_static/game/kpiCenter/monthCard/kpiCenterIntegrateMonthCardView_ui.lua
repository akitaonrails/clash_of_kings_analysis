----------------------------
-- Author: Elex
-- Date: 2025-04-18 Friday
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
local kpiCenterIntegrateMonthCardView_ui = class("kpiCenterIntegrateMonthCardView_ui")

--#ui propertys


--#function
function kpiCenterIntegrateMonthCardView_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterIntegrateMonthCardView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("kpiCenterIntegrateMonthCardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function kpiCenterIntegrateMonthCardView_ui:initLang()
end

function kpiCenterIntegrateMonthCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterIntegrateMonthCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterIntegrateMonthCardView_ui:onPowerBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPowerBtnClick", pSender, event)
end

function kpiCenterIntegrateMonthCardView_ui:onExpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExpBtnClick", pSender, event)
end

function kpiCenterIntegrateMonthCardView_ui:onShopBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopBtnClick", pSender, event)
end

function kpiCenterIntegrateMonthCardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTable", "game.kpiCenter.monthCard.kpiCenterIntegrateMonthCardCell", 1, 5, "kpiCenterIntegrateMonthCardCell")
	TableViewSmoker:createView(self, "m_listTableNoExtra", "game.kpiCenter.monthCard.kpiCenterIntegrateMonthCardCell", 1, 5, "kpiCenterIntegrateMonthCardCell")
end

function kpiCenterIntegrateMonthCardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return kpiCenterIntegrateMonthCardView_ui

