----------------------------
-- Author: Elex
-- Date: 2020-08-28 Friday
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
local MillionSoldiersCell_ui = class("MillionSoldiersCell_ui")

--#ui propertys


--#function
function MillionSoldiersCell_ui:create(owner, viewType, paramTable)
	local ret = MillionSoldiersCell_ui.new()
	CustomUtility:LoadUi("MillionSoldiersCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MillionSoldiersCell_ui:initLang()
end

function MillionSoldiersCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MillionSoldiersCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MillionSoldiersCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return MillionSoldiersCell_ui

