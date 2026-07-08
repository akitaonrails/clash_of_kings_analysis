----------------------------
-- Author: Elex
-- Date: 2024-07-05 Friday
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
local SkyCityShopClubCellNode_ui = class("SkyCityShopClubCellNode_ui")

--#ui propertys


--#function
function SkyCityShopClubCellNode_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubCellNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopClubCellNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubCellNode_ui:initLang()
end

function SkyCityShopClubCellNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubCellNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopClubCellNode_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function SkyCityShopClubCellNode_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function SkyCityShopClubCellNode_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return SkyCityShopClubCellNode_ui

