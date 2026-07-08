----------------------------
-- Author: Elex
-- Date: 2022-12-19 Monday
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
local ThemeGuideKingHeroTableCell_ui = class("ThemeGuideKingHeroTableCell_ui")

--#ui propertys


--#function
function ThemeGuideKingHeroTableCell_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideKingHeroTableCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideKingHeroTableCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideKingHeroTableCell_ui:initLang()
end

function ThemeGuideKingHeroTableCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideKingHeroTableCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ThemeGuideKingHeroTableCell_ui

