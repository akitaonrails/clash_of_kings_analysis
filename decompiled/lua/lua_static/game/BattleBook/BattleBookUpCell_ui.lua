----------------------------
-- Author: Elex
-- Date: 2022-09-01 Thursday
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
local BattleBookUpCell_ui = class("BattleBookUpCell_ui")

--#ui propertys


--#function
function BattleBookUpCell_ui:create(owner, viewType, paramTable)
	local ret = BattleBookUpCell_ui.new()
	CustomUtility:LoadUi("BattleBookUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookUpCell_ui:initLang()
end

function BattleBookUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleBookUpCell_ui

