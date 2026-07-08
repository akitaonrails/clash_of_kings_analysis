----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local RechargeLegendKingdomView_ui = class("RechargeLegendKingdomView_ui")

--#ui propertys


--#function
function RechargeLegendKingdomView_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendKingdomView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("RechargeLegendKingdomView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeLegendKingdomView_ui:initLang()
	ButtonSmoker:setText(self.btn_Charge, "101101")
end

function RechargeLegendKingdomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendKingdomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendKingdomView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function RechargeLegendKingdomView_ui:onClickChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChargeBtn", pSender, event)
end

function RechargeLegendKingdomView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardListNode", "game.RechargeLegendKingdom.RechargeLegendKingdomCell", 1, 8, "RechargeLegendKingdomCell")
end

function RechargeLegendKingdomView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeLegendKingdomView_ui

