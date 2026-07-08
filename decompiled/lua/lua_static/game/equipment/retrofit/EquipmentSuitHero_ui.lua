----------------------------
-- Author: Elex
-- Date: 2022-01-21 Friday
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
local EquipmentSuitHero_ui = class("EquipmentSuitHero_ui")

--#ui propertys


--#function
function EquipmentSuitHero_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSuitHero_ui.new()
	CustomUtility:LoadUi("EquipmentSuitHero.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSuitHero_ui:initLang()
end

function EquipmentSuitHero_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSuitHero_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSuitHero_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return EquipmentSuitHero_ui

