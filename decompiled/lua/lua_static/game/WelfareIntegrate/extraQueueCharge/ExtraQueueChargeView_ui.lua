----------------------------
-- Author: Elex
-- Date: 2026-03-05 Thursday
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
local ExtraQueueChargeView_ui = class("ExtraQueueChargeView_ui")

--#ui propertys


--#function
function ExtraQueueChargeView_ui:create(owner, viewType, paramTable)
	local ret = ExtraQueueChargeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("ExtraQueueChargeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ExtraQueueChargeView_ui:initLang()
	LabelSmoker:setText(self.m_labelBuyOne, "101237")
	LabelSmoker:setText(self.m_awardLabel, "660062")
end

function ExtraQueueChargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExtraQueueChargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExtraQueueChargeView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function ExtraQueueChargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.extraQueueCharge.ExtraQueueChargeCell", 0, 5, "ExtraQueueChargeCell")
end

function ExtraQueueChargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ExtraQueueChargeView_ui

