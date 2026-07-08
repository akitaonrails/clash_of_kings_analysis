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
local BuyPackgeDailyView_ui = class("BuyPackgeDailyView_ui")

--#ui propertys


--#function
function BuyPackgeDailyView_ui:create(owner, viewType, paramTable)
	local ret = BuyPackgeDailyView_ui.new()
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

function BuyPackgeDailyView_ui:initLang()
end

function BuyPackgeDailyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyPackgeDailyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyPackgeDailyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyLayer", 1, 1, "BuyPackgeDailyLayer")
end

function BuyPackgeDailyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BuyPackgeDailyView_ui

