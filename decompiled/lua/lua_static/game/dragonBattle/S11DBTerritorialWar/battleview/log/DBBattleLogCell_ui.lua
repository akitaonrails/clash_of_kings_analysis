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
local DBBattleLogCell_ui = class("DBBattleLogCell_ui")

--#ui propertys


--#function
function DBBattleLogCell_ui:create(owner, viewType, paramTable)
	local ret = DBBattleLogCell_ui.new()
	CustomUtility:LoadUi("BattleLogCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBBattleLogCell_ui:initLang()
end

function DBBattleLogCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBBattleLogCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBBattleLogCell_ui:onGotoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoClick", pSender, event)
end

return DBBattleLogCell_ui

