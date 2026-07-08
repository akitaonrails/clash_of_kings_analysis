----------------------------
-- Author: Elex
-- Date: 2019-04-08 Monday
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
local integrateMonthCardView_ui = class("integrateMonthCardView_ui")

--#ui propertys


--#function
function integrateMonthCardView_ui:create(owner, viewType, paramTable)
	local ret = integrateMonthCardView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("integrateMonthCardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateMonthCardView_ui:initLang()
end

function integrateMonthCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateMonthCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateMonthCardView_ui:onPowerBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPowerBtnClick", pSender, event)
end

function integrateMonthCardView_ui:onExpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExpBtnClick", pSender, event)
end

function integrateMonthCardView_ui:onShopBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopBtnClick", pSender, event)
end

function integrateMonthCardView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function integrateMonthCardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTable", "game.WelfareIntegrate.monthCard.integrateMonthCardCell", 1, 5, "integrateMonthCardCell")
	TableViewSmoker:createView(self, "m_listTableNoExtra", "game.WelfareIntegrate.monthCard.integrateMonthCardCell", 1, 5, "integrateMonthCardCell")
end

function integrateMonthCardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateMonthCardView_ui

