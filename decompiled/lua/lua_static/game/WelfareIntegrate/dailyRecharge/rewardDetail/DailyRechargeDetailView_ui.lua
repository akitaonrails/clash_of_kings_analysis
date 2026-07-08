----------------------------
-- Author: Elex
-- Date: 2017-10-19 Thursday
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
local DailyRechargeDetailView_ui = class("DailyRechargeDetailView_ui")

--#ui propertys


--#function
function DailyRechargeDetailView_ui:create(owner, viewType,s)
	local ret = DailyRechargeDetailView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DailyRechargeDetailView.ccbi", ret, owner, true, viewType,s)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function DailyRechargeDetailView_ui:initLang()
end

function DailyRechargeDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyRechargeDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DailyRechargeDetailView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function DailyRechargeDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailCell", 1, 9, "DailyRechargeDetailCell")
end

function DailyRechargeDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DailyRechargeDetailView_ui

