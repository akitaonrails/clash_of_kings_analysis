----------------------------
-- Author: Elex
-- Date: 2026-05-15 Friday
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
local ManagerKingdomNode_ui = class("ManagerKingdomNode_ui")

--#ui propertys


--#function
function ManagerKingdomNode_ui:create(owner, viewType, paramTable)
	local ret = ManagerKingdomNode_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("ManagerKingdomNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ManagerKingdomNode_ui:initLang()
end

function ManagerKingdomNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ManagerKingdomNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ManagerKingdomNode_ui:onClickKingNode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKingNode", pSender, event)
end

function ManagerKingdomNode_ui:onClickFlagArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFlagArea", pSender, event)
end

function ManagerKingdomNode_ui:onClickPalaceArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPalaceArea", pSender, event)
end

function ManagerKingdomNode_ui:onClickGiftArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGiftArea", pSender, event)
end

function ManagerKingdomNode_ui:onClickKingdomArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKingdomArea", pSender, event)
end

function ManagerKingdomNode_ui:onChangeNameClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeNameClick", pSender, event)
end

return ManagerKingdomNode_ui

