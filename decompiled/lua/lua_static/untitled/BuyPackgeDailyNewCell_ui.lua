----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local BuyPackgeDailyNewCell_ui = class("BuyPackgeDailyNewCell_ui")

--#ui propertys


--#function
function BuyPackgeDailyNewCell_ui:create(owner, viewType, paramTable)
	local ret = BuyPackgeDailyNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BuyPackgeDailyNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuyPackgeDailyNewCell_ui:initLang()
end

function BuyPackgeDailyNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyPackgeDailyNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyPackgeDailyNewCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function BuyPackgeDailyNewCell_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function BuyPackgeDailyNewCell_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

return BuyPackgeDailyNewCell_ui

