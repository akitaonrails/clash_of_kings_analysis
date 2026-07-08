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
local DragonBattleS8ShopNode_ui = class("DragonBattleS8ShopNode_ui")

--#ui propertys


--#function
function DragonBattleS8ShopNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ShopNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ShopNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ShopNode_ui:initLang()
end

function DragonBattleS8ShopNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ShopNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ShopNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return DragonBattleS8ShopNode_ui

