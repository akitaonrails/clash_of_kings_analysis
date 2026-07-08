----------------------------
-- Author: Elex
-- Date: 2021-01-05 Tuesday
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
local AncestralBuffCell_ui = class("AncestralBuffCell_ui")

--#ui propertys


--#function
function AncestralBuffCell_ui:create(owner, viewType, paramTable)
	local ret = AncestralBuffCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralBuffCell_ui:initLang()
end

function AncestralBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralBuffCell_ui

