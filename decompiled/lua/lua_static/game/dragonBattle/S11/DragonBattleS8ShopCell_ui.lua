----------------------------
-- Author: Elex
-- Date: 2023-11-03 Friday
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
local DragonBattleS8ShopCell_ui = class("DragonBattleS8ShopCell_ui")

--#ui propertys


--#function
function DragonBattleS8ShopCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ShopCell_ui:initLang()
end

function DragonBattleS8ShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return DragonBattleS8ShopCell_ui

