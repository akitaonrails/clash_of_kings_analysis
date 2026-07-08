----------------------------
-- Author: Elex
-- Date: 2017-09-06 18:20:39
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
local OnePurchaseCell_ui = class("OnePurchaseCell_ui")

--#ui propertys


--#function
function OnePurchaseCell_ui:create(owner, viewType)
	local ret = OnePurchaseCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("OnePurchaseCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnePurchaseCell_ui:initLang()
end

function OnePurchaseCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OnePurchaseCell_ui:onBuyButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButton1Click", pSender, event)
end

function OnePurchaseCell_ui:onBuyButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButton2Click", pSender, event)
end

function OnePurchaseCell_ui:onBuyButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButton2Click", pSender, event)
end

function OnePurchaseCell_ui:onOpenButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenButtonClick", pSender, event)
end

function OnePurchaseCell_ui:onLogButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLogButtonClick", pSender, event)
end

return OnePurchaseCell_ui

