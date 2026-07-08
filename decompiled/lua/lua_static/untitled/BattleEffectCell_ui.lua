----------------------------
-- Author: Elex
-- Date: 2024-12-24 Tuesday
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
local BattleEffectCell_ui = class("BattleEffectCell_ui")

--#ui propertys


--#function
function BattleEffectCell_ui:create(owner, viewType, paramTable)
	local ret = BattleEffectCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattleEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleEffectCell_ui:initLang()
end

function BattleEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattleEffectCell_ui

