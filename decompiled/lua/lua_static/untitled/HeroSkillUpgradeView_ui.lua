----------------------------
-- Author: Elex
-- Date: 2025-08-04 Monday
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
local HeroSkillUpgradeView_ui = class("HeroSkillUpgradeView_ui")

--#ui propertys


--#function
function HeroSkillUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = HeroSkillUpgradeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroSkillUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroSkillUpgradeView_ui:initLang()
	LabelSmoker:setText(self.m_titleName, "160004")
	LabelSmoker:setText(self.m_levelSignLbl, "108634")
	LabelSmoker:setText(self.m_PropSignLbl, "5600168")
	ButtonSmoker:setText(self.m_upgradeBtn, "10010063")
end

function HeroSkillUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroSkillUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroSkillUpgradeView_ui:onGetItemClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetItemClick1", pSender, event)
end

function HeroSkillUpgradeView_ui:onGetItemClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetItemClick2", pSender, event)
end

function HeroSkillUpgradeView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return HeroSkillUpgradeView_ui

