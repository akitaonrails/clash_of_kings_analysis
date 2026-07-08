----------------------------
-- Author: Elex
-- Date: 2022-11-11 Friday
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
local ThemeGuideCultivateMaterial_ui = class("ThemeGuideCultivateMaterial_ui")

--#ui propertys


--#function
function ThemeGuideCultivateMaterial_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideCultivateMaterial_ui.new()
	CustomUtility:LoadUi("ThemeGuideCultivateMaterial.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideCultivateMaterial_ui:initLang()
end

function ThemeGuideCultivateMaterial_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideCultivateMaterial_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideCultivateMaterial_ui:onControlButtonAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonAdd", pSender, event)
end

return ThemeGuideCultivateMaterial_ui

