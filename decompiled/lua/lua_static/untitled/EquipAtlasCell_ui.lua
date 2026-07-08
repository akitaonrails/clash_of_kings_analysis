----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local EquipAtlasCell_ui = class("EquipAtlasCell_ui")

--#ui propertys


--#function
function EquipAtlasCell_ui:create(owner, viewType, paramTable)
	local ret = EquipAtlasCell_ui.new()
	CustomUtility:LoadUi("EquipAtlasCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipAtlasCell_ui:initLang()
end

function EquipAtlasCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipAtlasCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipAtlasCell_ui

