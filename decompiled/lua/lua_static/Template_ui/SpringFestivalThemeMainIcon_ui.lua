----------------------------
-- Author: Elex
-- Date: 2022-12-23 Friday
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
local SpringFestivalThemeMainIcon_ui = class("SpringFestivalThemeMainIcon_ui")

--#ui propertys


--#function
function SpringFestivalThemeMainIcon_ui:create(owner, viewType, paramTable)
	local ret = SpringFestivalThemeMainIcon_ui.new()
	CustomUtility:LoadUi("SpringFestivalThemeMainIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SpringFestivalThemeMainIcon_ui:initLang()
end

function SpringFestivalThemeMainIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringFestivalThemeMainIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SpringFestivalThemeMainIcon_ui

