----------------------------
-- Author: Elex
-- Date: 2024-12-03 Tuesday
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
local RamadanShopCell_ui = class("RamadanShopCell_ui")

--#ui propertys


--#function
function RamadanShopCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RamadanShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanShopCell_ui:initLang()
end

function RamadanShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanShopCell_ui:onBuyButtonClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick1", pSender, event)
end

function RamadanShopCell_ui:onBuyButtonClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick2", pSender, event)
end

return RamadanShopCell_ui

