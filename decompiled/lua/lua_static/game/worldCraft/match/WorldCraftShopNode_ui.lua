----------------------------
-- Author: Elex
-- Date: 2020-06-19 Friday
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
local WorldCraftShopNode_ui = class("WorldCraftShopNode_ui")

--#ui propertys


--#function
function WorldCraftShopNode_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftShopNode_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftShopNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftShopNode_ui:initLang()
end

function WorldCraftShopNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftShopNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftShopNode_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function WorldCraftShopNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function WorldCraftShopNode_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return WorldCraftShopNode_ui

