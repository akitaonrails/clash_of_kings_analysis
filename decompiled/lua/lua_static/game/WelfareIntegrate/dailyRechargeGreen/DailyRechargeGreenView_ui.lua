----------------------------
-- Author: Elex
-- Date: 2020-08-06 Thursday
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
local DailyRechargeGreenView_ui = class("DailyRechargeGreenView_ui")

--#ui propertys


--#function
function DailyRechargeGreenView_ui:create(owner, viewType, paramTable)
	local ret = DailyRechargeGreenView_ui.new()
	CustomUtility:LoadUi("DailyRechargeGreenView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DailyRechargeGreenView_ui:initLang()
end

function DailyRechargeGreenView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyRechargeGreenView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DailyRechargeGreenView_ui:onGetRwdClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRwdClicked", pSender, event)
end

function DailyRechargeGreenView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableViewRwd", "game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenRwdCell", 0, 6, "integrateDailyRechargeRwdCell_V2")
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenCell", 1, 6, "integrateDailyRechargeCell_V2")
end

function DailyRechargeGreenView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DailyRechargeGreenView_ui

