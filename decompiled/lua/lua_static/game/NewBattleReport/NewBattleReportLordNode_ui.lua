----------------------------
-- Author: Elex
-- Date: 2026-06-16 Tuesday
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
local NewBattleReportLordNode_ui = class("NewBattleReportLordNode_ui")

--#ui propertys


--#function
function NewBattleReportLordNode_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportLordNode_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport3_Lord.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportLordNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF14, "361101")
end

function NewBattleReportLordNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportLordNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewBattleReportLordNode_ui

