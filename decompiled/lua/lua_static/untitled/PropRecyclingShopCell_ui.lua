----------------------------
-- Author: Elex
-- Date: 2026-02-03 Tuesday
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
local PropRecyclingShopCell_ui = class("PropRecyclingShopCell_ui")

--#ui propertys


--#function
function PropRecyclingShopCell_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PropRecyclingShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingShopCell_ui:initLang()
end

function PropRecyclingShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return PropRecyclingShopCell_ui

