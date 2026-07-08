----------------------------
-- Author: Elex
-- Date: 2019-08-20 Tuesday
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
local integrateFirstChargeView_ui = class("integrateFirstChargeView_ui")

--#ui propertys


--#function
function integrateFirstChargeView_ui:create(owner, viewType, paramTable)
	local ret = integrateFirstChargeView_ui.new()
	CustomUtility:LoadUi("integrateFirstChargeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateFirstChargeView_ui:initLang()
end

function integrateFirstChargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateFirstChargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateFirstChargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.firstCharge.integrateFirstChargeLayer", 1, 1, "integrateFirstChargeLayer")
end

function integrateFirstChargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateFirstChargeView_ui

