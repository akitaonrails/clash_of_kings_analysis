----------------------------
-- Author: Elex
-- Date: 2024-08-05 Monday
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
local EquipmentGemDecomposingViewCell_ui = class("EquipmentGemDecomposingViewCell_ui")

--#ui propertys


--#function
function EquipmentGemDecomposingViewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemDecomposingViewCell_ui.new()
	CustomUtility:LoadUi("EquipmentGemDecomposingViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemDecomposingViewCell_ui:initLang()
end

function EquipmentGemDecomposingViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemDecomposingViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemDecomposingViewCell_ui

