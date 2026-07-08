----------------------------
-- Author: Elex
-- Date: 2023-09-17 Sunday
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
local DigTreasureActCell_ui = class("DigTreasureActCell_ui")

--#ui propertys


--#function
function DigTreasureActCell_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureActCell_ui.new()
	CustomUtility:LoadUi("DigTreasureActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureActCell_ui:initLang()
end

function DigTreasureActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DigTreasureActCell_ui

