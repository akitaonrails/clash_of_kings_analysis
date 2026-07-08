----------------------------
-- Author: Elex
-- Date: 2018-12-08 Saturday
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
local HeroSkinCell_ui = class("HeroSkinCell_ui")

--#ui propertys


--#function
function HeroSkinCell_ui:create(owner, viewType, paramTable)
	local ret = HeroSkinCell_ui.new()
	CustomUtility:LoadUi("HeroSkinCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroSkinCell_ui:initLang()
end

function HeroSkinCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroSkinCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroSkinCell_ui

