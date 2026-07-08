----------------------------
-- Author: Elex
-- Date: 2026-05-14 Thursday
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
local ManagerKingdomCell_ui = class("ManagerKingdomCell_ui")

--#ui propertys


--#function
function ManagerKingdomCell_ui:create(owner, viewType, paramTable)
	local ret = ManagerKingdomCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("ManagerKingdomCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ManagerKingdomCell_ui:initLang()
end

function ManagerKingdomCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ManagerKingdomCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ManagerKingdomCell_ui:onResClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResClick", pSender, event)
end

function ManagerKingdomCell_ui:onResClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResClick", pSender, event)
end

function ManagerKingdomCell_ui:onResClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResClick", pSender, event)
end

function ManagerKingdomCell_ui:onResClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResClick", pSender, event)
end

function ManagerKingdomCell_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

function ManagerKingdomCell_ui:onModifyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onModifyClick", pSender, event)
end

return ManagerKingdomCell_ui

