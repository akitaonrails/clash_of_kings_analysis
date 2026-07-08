----------------------------
-- Author: Elex
-- Date: 2023-07-25 Tuesday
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
local RacingExchangeStoreCell_ui = class("RacingExchangeStoreCell_ui")

--#ui propertys


--#function
function RacingExchangeStoreCell_ui:create(owner, viewType, paramTable)
	local ret = RacingExchangeStoreCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("RacingExchangeStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingExchangeStoreCell_ui:initLang()
end

function RacingExchangeStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingExchangeStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingExchangeStoreCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return RacingExchangeStoreCell_ui

