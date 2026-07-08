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
local BattleBookSelectNewCell_ui = class("BattleBookSelectNewCell_ui")

--#ui propertys


--#function
function BattleBookSelectNewCell_ui:create(owner, viewType, paramTable)
	local ret = BattleBookSelectNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattleBookSelectNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookSelectNewCell_ui:initLang()
end

function BattleBookSelectNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookSelectNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleBookSelectNewCell_ui

