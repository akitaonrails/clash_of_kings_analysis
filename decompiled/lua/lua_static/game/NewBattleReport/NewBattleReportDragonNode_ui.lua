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
local NewBattleReportDragonNode_ui = class("NewBattleReportDragonNode_ui")

--#ui propertys


--#function
function NewBattleReportDragonNode_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportDragonNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NEW_BattleReport3_Dragon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportDragonNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF14, "361103")
	LabelSmoker:setText(self.m_pLabelTTF191, "361108")
	LabelSmoker:setText(self.m_pLabelTTF194, "361108")
	LabelSmoker:setText(self.m_pLabelTTF192, "361108")
	LabelSmoker:setText(self.m_pLabelTTF193, "361108")
end

function NewBattleReportDragonNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportDragonNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportDragonNode_ui:onClickShowDragon1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragon1", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowSkill1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill1", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragonDLS1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragonDLS1", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragon2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragon2", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowSkill2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill2", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragonDLS2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragonDLS2", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragon3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragon3", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowSkill3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill3", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragonDLS3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragonDLS3", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragon4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragon4", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowSkill4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill4", pSender, event)
end

function NewBattleReportDragonNode_ui:onClickShowDragonDLS4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragonDLS4", pSender, event)
end

return NewBattleReportDragonNode_ui

