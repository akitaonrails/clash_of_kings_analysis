----------------------------
-- Author: Elex
-- Date: 2022-09-15 Thursday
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
local BattleBookSelectCell_ui = class("BattleBookSelectCell_ui")

--#ui propertys


--#function
function BattleBookSelectCell_ui:create(owner, viewType, paramTable)
	local ret = BattleBookSelectCell_ui.new()
	CustomUtility:LoadUi("BattleBookSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookSelectCell_ui:initLang()
end

function BattleBookSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleBookSelectCell_ui

