----------------------------
-- Author: Elex
-- Date: 2024-06-07 Friday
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
local SBFBattleShopCell_ui = class("SBFBattleShopCell_ui")

--#ui propertys


--#function
function SBFBattleShopCell_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleShopCell_ui:initLang()
end

function SBFBattleShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleShopCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return SBFBattleShopCell_ui

