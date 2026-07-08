----------------------------
-- Author: Elex
-- Date: 2018-05-24 Thursday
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
local DragonBattleDataComparisonView_ui = class("DragonBattleDataComparisonView_ui")

--#ui propertys


--#function
function DragonBattleDataComparisonView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleDataComparisonView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("DragonBattleDataComparisonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleDataComparisonView_ui:initLang()
end

function DragonBattleDataComparisonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleDataComparisonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleDataComparisonView_ui

