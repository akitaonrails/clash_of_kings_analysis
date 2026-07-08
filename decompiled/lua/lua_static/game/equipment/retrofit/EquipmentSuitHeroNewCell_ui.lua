----------------------------
-- Author: Elex
-- Date: 2024-08-29 Thursday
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
local EquipmentSuitHeroNewCell_ui = class("EquipmentSuitHeroNewCell_ui")

--#ui propertys


--#function
function EquipmentSuitHeroNewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSuitHeroNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentSuitHeroNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSuitHeroNewCell_ui:initLang()
end

function EquipmentSuitHeroNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSuitHeroNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentSuitHeroNewCell_ui

