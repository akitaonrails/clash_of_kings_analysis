----------------------------
-- Author: Elex
-- Date: 2019-03-13 Wednesday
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
local RechargeLegendViewV1_ui = class("RechargeLegendViewV1_ui")

--#ui propertys


--#function
function RechargeLegendViewV1_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendViewV1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("RechargeLegendView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeLegendViewV1_ui:initLang()
end

function RechargeLegendViewV1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendViewV1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendViewV1_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function RechargeLegendViewV1_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function RechargeLegendViewV1_ui:onRechargeClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRechargeClicked", pSender, event)
end

function RechargeLegendViewV1_ui:onClickChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChargeBtn", pSender, event)
end

function RechargeLegendViewV1_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardListNode", "game.RechargeLegend.RechargeLegendCellV1", 1, 10, "RechargeLegendCell")
end

function RechargeLegendViewV1_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeLegendViewV1_ui

