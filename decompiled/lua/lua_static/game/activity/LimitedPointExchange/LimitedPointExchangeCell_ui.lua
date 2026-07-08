----------------------------
-- Author: Elex
-- Date: 2022-04-22 Friday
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
local LimitedPointExchangeCell_ui = class("LimitedPointExchangeCell_ui")

--#ui propertys


--#function
function LimitedPointExchangeCell_ui:create(owner, viewType, paramTable)
	local ret = LimitedPointExchangeCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LimitedPointExchangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LimitedPointExchangeCell_ui:initLang()
end

function LimitedPointExchangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitedPointExchangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LimitedPointExchangeCell_ui:onClickBtnExchange1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange1", pSender, event)
end

function LimitedPointExchangeCell_ui:onClickBtnExchange2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange2", pSender, event)
end

function LimitedPointExchangeCell_ui:onClickBtnExchange3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange3", pSender, event)
end

return LimitedPointExchangeCell_ui

