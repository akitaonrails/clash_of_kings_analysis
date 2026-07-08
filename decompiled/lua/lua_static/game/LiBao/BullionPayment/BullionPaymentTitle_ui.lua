----------------------------
-- Author: Elex
-- Date: 2025-03-28 Friday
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
local BullionPaymentTitle_ui = class("BullionPaymentTitle_ui")

--#ui propertys


--#function
function BullionPaymentTitle_ui:create(owner, viewType, paramTable)
	local ret = BullionPaymentTitle_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("BullionPaymentTitle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BullionPaymentTitle_ui:initLang()
end

function BullionPaymentTitle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BullionPaymentTitle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BullionPaymentTitle_ui:onButtonBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBuy", pSender, event)
end

function BullionPaymentTitle_ui:onButtonChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonChange", pSender, event)
end

return BullionPaymentTitle_ui

