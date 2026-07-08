----------------------------
-- Author: Elex
-- Date: 2025-08-21 Thursday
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
local SmashGoldCoinsNewShopCell_ui = class("SmashGoldCoinsNewShopCell_ui")

--#ui propertys


--#function
function SmashGoldCoinsNewShopCell_ui:create(owner, viewType, paramTable)
	local ret = SmashGoldCoinsNewShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SmashGoldCoinsNewShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SmashGoldCoinsNewShopCell_ui:initLang()
end

function SmashGoldCoinsNewShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SmashGoldCoinsNewShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SmashGoldCoinsNewShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return SmashGoldCoinsNewShopCell_ui

