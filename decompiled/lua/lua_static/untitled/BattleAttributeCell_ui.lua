----------------------------
-- Author: Elex
-- Date: 2024-12-18 Wednesday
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
local BattleAttributeCell_ui = class("BattleAttributeCell_ui")

--#ui propertys


--#function
function BattleAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = BattleAttributeCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattleAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleAttributeCell_ui:initLang()
end

function BattleAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleAttributeCell_ui

