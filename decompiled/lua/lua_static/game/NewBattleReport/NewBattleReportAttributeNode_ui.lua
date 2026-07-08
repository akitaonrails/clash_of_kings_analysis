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
local NewBattleReportAttributeNode_ui = class("NewBattleReportAttributeNode_ui")

--#ui propertys


--#function
function NewBattleReportAttributeNode_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportAttributeNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NEW_BattleReport3_Attribute.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportAttributeNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF14, "361114")
	LabelSmoker:setText(self.m_pLabelTTF201, "361104")
	LabelSmoker:setText(self.m_pLabelTTF202, "361105")
	LabelSmoker:setText(self.m_pLabelTTF203, "361106")
	LabelSmoker:setText(self.m_pLabelTTF26, "114114")
end

function NewBattleReportAttributeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportAttributeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportAttributeNode_ui:onClickShowAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAll", pSender, event)
end

function NewBattleReportAttributeNode_ui:onClickShowHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowHero", pSender, event)
end

function NewBattleReportAttributeNode_ui:onClickShowDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDragon", pSender, event)
end

function NewBattleReportAttributeNode_ui:onClickShowDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDetail", pSender, event)
end

return NewBattleReportAttributeNode_ui

