----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local integrateFirstChargeLayer_ui = class("integrateFirstChargeLayer_ui")

--#ui propertys


--#function
function integrateFirstChargeLayer_ui:create(owner, viewType, paramTable)
	local ret = integrateFirstChargeLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("integrateFirstChargeLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateFirstChargeLayer_ui:initLang()
	LabelSmoker:setText(self.m_labelBuyOne, "101237")
	LabelSmoker:setText(self.m_awardLabel, "660062")
end

function integrateFirstChargeLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateFirstChargeLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateFirstChargeLayer_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function integrateFirstChargeLayer_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.firstCharge.integrateFirstChargeCell", 0, 5, "integrateFirstChargeCell")
end

function integrateFirstChargeLayer_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateFirstChargeLayer_ui

