----------------------------
-- Author: Elex
-- Date: 2020-02-07 Friday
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
local AllStoreMonthCoinCell_ui = class("AllStoreMonthCoinCell_ui")

--#ui propertys


--#function
function AllStoreMonthCoinCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreMonthCoinCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllStoreMonthCoinCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreMonthCoinCell_ui:initLang()
end

function AllStoreMonthCoinCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreMonthCoinCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreMonthCoinCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return AllStoreMonthCoinCell_ui

