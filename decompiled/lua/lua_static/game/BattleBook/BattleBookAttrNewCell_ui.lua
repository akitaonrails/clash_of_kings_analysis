----------------------------
-- Author: Elex
-- Date: 2025-09-16 Tuesday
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
local BattleBookAttrNewCell_ui = class("BattleBookAttrNewCell_ui")

--#ui propertys


--#function
function BattleBookAttrNewCell_ui:create(owner, viewType, paramTable)
	local ret = BattleBookAttrNewCell_ui.new()
	CustomUtility:LoadUi("BattleBookAttrNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookAttrNewCell_ui:initLang()
end

function BattleBookAttrNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookAttrNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleBookAttrNewCell_ui

