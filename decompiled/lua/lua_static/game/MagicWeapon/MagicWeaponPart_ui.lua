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
local MagicWeaponPart_ui = class("MagicWeaponPart_ui")

--#ui propertys


--#function
function MagicWeaponPart_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponPart_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicWeaponPart.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponPart_ui:initLang()
end

function MagicWeaponPart_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponPart_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponPart_ui:onClickWeapon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWeapon", pSender, event)
end

function MagicWeaponPart_ui:onClickRune(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRune", pSender, event)
end

return MagicWeaponPart_ui

