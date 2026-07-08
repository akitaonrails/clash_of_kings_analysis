----------------------------
-- Author: Elex
-- Date: 2019-04-28 Sunday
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
local DragonBattleReportCell1_ui = class("DragonBattleReportCell1_ui")

--#ui propertys


--#function
function DragonBattleReportCell1_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleReportCell1_ui.new()
	CustomUtility:LoadUi("DragonBattleReportCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleReportCell1_ui:initLang()
end

function DragonBattleReportCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleReportCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleReportCell1_ui

