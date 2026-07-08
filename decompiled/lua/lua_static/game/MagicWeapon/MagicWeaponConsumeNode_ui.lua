----------------------------
-- Author: Elex
-- Date: 2026-03-27 Friday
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
local MagicWeaponConsumeNode_ui = class("MagicWeaponConsumeNode_ui")

--#ui propertys


--#function
function MagicWeaponConsumeNode_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponConsumeNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MagicWeaponConsumeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponConsumeNode_ui:initLang()
end

function MagicWeaponConsumeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponConsumeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponConsumeNode_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return MagicWeaponConsumeNode_ui

