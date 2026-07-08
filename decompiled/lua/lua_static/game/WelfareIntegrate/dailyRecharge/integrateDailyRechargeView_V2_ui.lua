----------------------------
-- Author: Elex
-- Date: 2019-12-16 Monday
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
local integrateDailyRechargeView_V2_ui = class("integrateDailyRechargeView_V2_ui")

--#ui propertys


--#function
function integrateDailyRechargeView_V2_ui:create(owner, viewType, paramTable)
	local ret = integrateDailyRechargeView_V2_ui.new()
	CustomUtility:LoadUi("integrateDailyRechargeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateDailyRechargeView_V2_ui:initLang()
end

function integrateDailyRechargeView_V2_ui:onGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoBtn", pSender, event)
end

function integrateDailyRechargeView_V2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDailyRechargeView_V2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDailyRechargeView_V2_ui:onGetRwdClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRwdClicked", pSender, event)
end

function integrateDailyRechargeView_V2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableViewRwd", "game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeRwdCell_V2", 0, 6, "integrateDailyRechargeRwdCell_V2")
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeCell_V2", 1, 6, "integrateDailyRechargeCell_V2")
end

function integrateDailyRechargeView_V2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

function integrateDailyRechargeView_V2_ui:onBtnBuyAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyAll", pSender, event)
end

return integrateDailyRechargeView_V2_ui

