----------------------------
-- Author: Elex
-- Date: 2024-02-05 Monday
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
local RamadanShopView_ui = class("RamadanShopView_ui")

--#ui propertys


--#function
function RamadanShopView_ui:create(owner, viewType, paramTable)
	local ret = RamadanShopView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanShopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanShopView_ui:initLang()
end

function RamadanShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanShopView_ui:onSupplyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSupplyClick", pSender, event)
end

function RamadanShopView_ui:onLimitClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLimitClick", pSender, event)
end

function RamadanShopView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RamadanShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.RamadanShop.RamadanShopCell", 1, 6, "RamadanShopCell")
end

function RamadanShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanShopView_ui

