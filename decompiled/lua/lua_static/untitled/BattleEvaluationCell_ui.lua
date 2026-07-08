----------------------------
-- Author: Elex
-- Date: 2024-12-16 Monday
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
local BattleEvaluationCell_ui = class("BattleEvaluationCell_ui")

--#ui propertys


--#function
function BattleEvaluationCell_ui:create(owner, viewType, paramTable)
	local ret = BattleEvaluationCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattleEvaluationCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleEvaluationCell_ui:initLang()
end

function BattleEvaluationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleEvaluationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleEvaluationCell_ui

