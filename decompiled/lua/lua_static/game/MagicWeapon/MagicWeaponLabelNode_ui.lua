----------------------------
-- Author: Elex
-- Date: 2026-03-31 Tuesday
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
local MagicWeaponLabelNode_ui = class("MagicWeaponLabelNode_ui")

--#ui propertys


--#function
function MagicWeaponLabelNode_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponLabelNode_ui.new()
	CustomUtility:LoadUi("MagicWeaponLabelNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponLabelNode_ui:initLang()
end

function MagicWeaponLabelNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponLabelNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MagicWeaponLabelNode_ui

