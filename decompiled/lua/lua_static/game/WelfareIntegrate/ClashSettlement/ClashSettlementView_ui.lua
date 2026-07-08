----------------------------
-- Author: Elex
-- Date: 2025-07-08 Tuesday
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
local ClashSettlementView_ui = class("ClashSettlementView_ui")

--#ui propertys


--#function
function ClashSettlementView_ui:create(owner, viewType, paramTable)
	local ret = ClashSettlementView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ClashSettlementView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ClashSettlementView_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "672874")
	LabelSmoker:setText(self.m_rankTxt, "52095511")
	LabelSmoker:setText(self.m_sorceDesc, "133105")
	MarqueeSmoker:setText(self.m_lblRewardRank, "52575164")
end

function ClashSettlementView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ClashSettlementView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ClashSettlementView_ui:onClickMethod(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMethod", pSender, event)
end

function ClashSettlementView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function ClashSettlementView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ClashSettlementView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.WelfareIntegrate.ClashSettlement.ClashSettlementCell", 1, 4, "ClashSettlementCell")
end

function ClashSettlementView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ClashSettlementView_ui

