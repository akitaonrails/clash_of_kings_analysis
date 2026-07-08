----------------------------
-- Author: Elex
-- Date: 2023-11-20 Monday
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
local RamadanShopViewNew_ui = class("RamadanShopViewNew_ui")

--#ui propertys


--#function
function RamadanShopViewNew_ui:create(owner, viewType, paramTable)
	local ret = RamadanShopViewNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanShopViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanShopViewNew_ui:initLang()
end

function RamadanShopViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanShopViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanShopViewNew_ui:onSupplyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSupplyClick", pSender, event)
end

function RamadanShopViewNew_ui:onLimitClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLimitClick", pSender, event)
end

function RamadanShopViewNew_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RamadanShopViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.RamadanShop.RamadanShopCell", 1, 6, "RamadanShopCell")
end

function RamadanShopViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanShopViewNew_ui

