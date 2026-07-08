----------------------------
-- Author: Elex
-- Date: 2023-11-22 Wednesday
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
local FamousCityTableCell_ui = class("FamousCityTableCell_ui")

--#ui propertys


--#function
function FamousCityTableCell_ui:create(owner, viewType, paramTable)
	local ret = FamousCityTableCell_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FamousCityTableCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FamousCityTableCell_ui:initLang()
end

function FamousCityTableCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FamousCityTableCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FamousCityTableCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return FamousCityTableCell_ui

