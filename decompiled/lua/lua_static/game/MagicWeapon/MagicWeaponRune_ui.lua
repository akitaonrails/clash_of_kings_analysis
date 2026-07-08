----------------------------
-- Author: Elex
-- Date: 2026-05-08 Friday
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
local MagicWeaponRune_ui = class("MagicWeaponRune_ui")

--#ui propertys


--#function
function MagicWeaponRune_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponRune_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicWeaponRune.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponRune_ui:initLang()
end

function MagicWeaponRune_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponRune_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponRune_ui:onClickRune(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRune", pSender, event)
end

return MagicWeaponRune_ui

