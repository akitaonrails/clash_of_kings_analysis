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
local integrateDailyRechargeView_ui = class("integrateDailyRechargeView_ui")

--#ui propertys


--#function
function integrateDailyRechargeView_ui:create(owner, viewType, paramTable)
	local ret = integrateDailyRechargeView_ui.new()
	CustomUtility:DoRes(0, true)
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

function integrateDailyRechargeView_ui:initLang()
end

function integrateDailyRechargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDailyRechargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDailyRechargeView_ui:onGetRwdClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRwdClicked", pSender, event)
end

function integrateDailyRechargeView_ui:onGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoBtn", pSender, event)
end

function integrateDailyRechargeView_ui:onBtnTouch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTouch", pSender, event)
end

function integrateDailyRechargeView_ui:onBtnBuyAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyAll", pSender, event)
end

function integrateDailyRechargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableViewRwd", "game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeRwdCell", 0, 6, "integrateDailyRechargeRwdCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeCell", 1, 6, "integrateDailyRechargeCell")
end

function integrateDailyRechargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateDailyRechargeView_ui

