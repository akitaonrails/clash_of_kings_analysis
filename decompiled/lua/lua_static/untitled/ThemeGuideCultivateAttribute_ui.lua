----------------------------
-- Author: Elex
-- Date: 2022-11-30 Wednesday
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
local ThemeGuideCultivateAttribute_ui = class("ThemeGuideCultivateAttribute_ui")

--#ui propertys


--#function
function ThemeGuideCultivateAttribute_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideCultivateAttribute_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideCultivateAttribute.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideCultivateAttribute_ui:initLang()
end

function ThemeGuideCultivateAttribute_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideCultivateAttribute_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ThemeGuideCultivateAttribute_ui

