----------------------------
-- Author: Elex
-- Date: 2021-03-19 Friday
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
local integrateMonthFundView_ui = class("integrateMonthFundView_ui")

--#ui propertys


--#function
function integrateMonthFundView_ui:create(owner, viewType, paramTable)
	local ret = integrateMonthFundView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("IntegrateMonthFundView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateMonthFundView_ui:initLang()
end

function integrateMonthFundView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateMonthFundView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateMonthFundView_ui:onBtn9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn9Click", pSender, event)
end

function integrateMonthFundView_ui:onBtn19Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn19Click", pSender, event)
end

function integrateMonthFundView_ui:onBtn49Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn49Click", pSender, event)
end

function integrateMonthFundView_ui:onBtn99Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn99Click", pSender, event)
end

function integrateMonthFundView_ui:onBtnGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetClick", pSender, event)
end

function integrateMonthFundView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.CommonPopup.MonthFundView.MonthFundCell", 1, 10, "MonthFundCell")
end

function integrateMonthFundView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateMonthFundView_ui

