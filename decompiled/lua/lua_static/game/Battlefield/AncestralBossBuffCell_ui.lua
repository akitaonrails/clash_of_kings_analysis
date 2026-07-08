----------------------------
-- Author: Elex
-- Date: 2019-01-04 Friday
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
local AncestralBossBuffCell_ui = class("AncestralBossBuffCell_ui")

--#ui propertys


--#function
function AncestralBossBuffCell_ui:create(owner, viewType, paramTable)
	local ret = AncestralBossBuffCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralBossBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralBossBuffCell_ui:initLang()
end

function AncestralBossBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralBossBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralBossBuffCell_ui

