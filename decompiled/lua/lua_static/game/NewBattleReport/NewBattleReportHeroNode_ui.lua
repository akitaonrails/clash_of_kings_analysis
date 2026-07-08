----------------------------
-- Author: Elex
-- Date: 2026-06-24 Wednesday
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
local NewBattleReportHeroNode_ui = class("NewBattleReportHeroNode_ui")

--#ui propertys


--#function
function NewBattleReportHeroNode_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportHeroNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NEW_BattleReport3_Hero.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportHeroNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF14, "361102")
	LabelSmoker:setText(self.m_pLabelTTF1945, "361107")
	LabelSmoker:setText(self.m_pLabelTTF1967, "361107")
end

function NewBattleReportHeroNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportHeroNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportHeroNode_ui:onClickShowHero1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowHero1", pSender, event)
end

function NewBattleReportHeroNode_ui:onClickShowAmulet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAmulet1", pSender, event)
end

function NewBattleReportHeroNode_ui:onClickShowHero2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowHero2", pSender, event)
end

function NewBattleReportHeroNode_ui:onClickShowAmulet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAmulet2", pSender, event)
end

return NewBattleReportHeroNode_ui

