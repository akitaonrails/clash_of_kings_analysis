----------------------------
-- Author: Elex
-- Date: 2022-12-14 Wednesday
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
local ThemeGuideMainPage2_ui = class("ThemeGuideMainPage2_ui")

--#ui propertys


--#function
function ThemeGuideMainPage2_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideMainPage2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideMainPage2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideMainPage2_ui:initLang()
end

function ThemeGuideMainPage2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideMainPage2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ThemeGuideMainPage2_ui

