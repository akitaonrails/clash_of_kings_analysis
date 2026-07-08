----------------------------
-- Author: Elex
-- Date: 2018-09-14 Friday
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
local DiamondDiscountView_ui = class("DiamondDiscountView_ui")

--#ui propertys


--#function
function DiamondDiscountView_ui:create(owner, viewType, paramTable)
	local ret = DiamondDiscountView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("DiamondDiscountView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DiamondDiscountView_ui:initLang()
end

function DiamondDiscountView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondDiscountView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DiamondDiscountView_ui:onControlButton90(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton90", pSender, event)
end

function DiamondDiscountView_ui:onPoolBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPoolBtnClick", pSender, event)
end

function DiamondDiscountView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function DiamondDiscountView_ui:onRefreshButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshButtonClick", pSender, event)
end

function DiamondDiscountView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function DiamondDiscountView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.DiamonDiscount.DiamondDiscountCell", 1, 6, "DiamondDiscountCell")
end

function DiamondDiscountView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DiamondDiscountView_ui

