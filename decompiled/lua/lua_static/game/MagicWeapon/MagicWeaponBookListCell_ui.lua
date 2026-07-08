----------------------------
-- Author: Elex
-- Date: 2026-05-07 Thursday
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
local MagicWeaponBookListCell_ui = class("MagicWeaponBookListCell_ui")

--#ui propertys


--#function
function MagicWeaponBookListCell_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponBookListCell_ui.new()
	CustomUtility:LoadUi("MagicWeaponBookListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponBookListCell_ui:initLang()
end

function MagicWeaponBookListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponBookListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MagicWeaponBookListCell_ui

