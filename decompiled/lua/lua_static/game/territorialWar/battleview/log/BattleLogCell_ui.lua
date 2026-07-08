----------------------------
-- Author: Elex
-- Date: 2023-04-11 Tuesday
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
local BattleLogCell_ui = class("BattleLogCell_ui")

--#ui propertys


--#function
function BattleLogCell_ui:create(owner, viewType, paramTable)
	local ret = BattleLogCell_ui.new()
	CustomUtility:LoadUi("BattleLogCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleLogCell_ui:initLang()
end

function BattleLogCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleLogCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleLogCell_ui:onGotoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoClick", pSender, event)
end

return BattleLogCell_ui

