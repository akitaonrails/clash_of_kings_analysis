----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCityShopItemCell_ui = class("SkyCityShopItemCell_ui")

--#ui propertys


--#function
function SkyCityShopItemCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopItemCell_ui:initLang()
end

function SkyCityShopItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopItemCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return SkyCityShopItemCell_ui

