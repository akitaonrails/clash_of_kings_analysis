----------------------------
-- Author: Elex
-- Date: 2019-08-07 Wednesday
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
local RacingBattleLogCell_ui = class("RacingBattleLogCell_ui")

--#ui propertys


--#function
function RacingBattleLogCell_ui:create(owner, viewType, paramTable)
	local ret = RacingBattleLogCell_ui.new()
	CustomUtility:LoadUi("RacingBattleLogCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingBattleLogCell_ui:initLang()
end

function RacingBattleLogCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingBattleLogCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingBattleLogCell_ui:onCheckClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckClick", pSender, event)
end

return RacingBattleLogCell_ui

