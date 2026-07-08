----------------------------
-- Author: Elex
-- Date: 2019-02-28 Thursday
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
local AllStoreMonthCoinView_ui = class("AllStoreMonthCoinView_ui")

--#ui propertys


--#function
function AllStoreMonthCoinView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreMonthCoinView_ui.new()
	CustomUtility:LoadUi("AllStoreMonthCoinView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreMonthCoinView_ui:initLang()
end

function AllStoreMonthCoinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreMonthCoinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreMonthCoinView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.shop.monthCoinShop.AllStoreMonthCoinCell", 1, 6, "AllStoreMonthCoinCell")
end

function AllStoreMonthCoinView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreMonthCoinView_ui

