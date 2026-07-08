----------------------------
-- Author: Elex
-- Date: 2026-06-15 Monday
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
local LimitTimeGiftCell_ui = class("LimitTimeGiftCell_ui")

--#ui propertys


--#function
function LimitTimeGiftCell_ui:create(owner, viewType, paramTable)
	local ret = LimitTimeGiftCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LimitTimeGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LimitTimeGiftCell_ui:initLang()
end

function LimitTimeGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitTimeGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LimitTimeGiftCell_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function LimitTimeGiftCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return LimitTimeGiftCell_ui

