----------------------------
-- Author: Elex
-- Date: 2021-05-31 Monday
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
local S4ShopNode_ui = class("S4ShopNode_ui")

--#ui propertys


--#function
function S4ShopNode_ui:create(owner, viewType, paramTable)
	local ret = S4ShopNode_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ShopNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ShopNode_ui:initLang()
end

function S4ShopNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ShopNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ShopNode_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function S4ShopNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function S4ShopNode_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return S4ShopNode_ui

