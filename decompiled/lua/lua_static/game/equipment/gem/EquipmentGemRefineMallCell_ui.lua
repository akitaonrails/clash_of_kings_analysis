----------------------------
-- Author: Elex
-- Date: 2021-04-01 Thursday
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
local EquipmentGemRefineMallCell_ui = class("EquipmentGemRefineMallCell_ui")

--#ui propertys


--#function
function EquipmentGemRefineMallCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineMallCell_ui.new()
	CustomUtility:LoadUi("EquipmentGemRefineMallCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineMallCell_ui:initLang()
end

function EquipmentGemRefineMallCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineMallCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineMallCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return EquipmentGemRefineMallCell_ui

