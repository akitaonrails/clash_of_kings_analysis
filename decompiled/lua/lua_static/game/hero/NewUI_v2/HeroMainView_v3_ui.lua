----------------------------
-- Author: Elex
-- Date: 2025-09-28 Sunday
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
local HeroMainView_v3_ui = class("HeroMainView_v3_ui")

--#ui propertys


--#function
function HeroMainView_v3_ui:create(owner, viewType, paramTable)
	local ret = HeroMainView_v3_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroMainView_v3.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroMainView_v3_ui:initLang()
	LabelSmoker:setText(self.m_badgelblSpecial, "671772")
	LabelSmoker:setText(self.m_labelAwake, "683451")
	MarqueeSmoker:setText(self.m_lblBadge, "681276")
	MarqueeSmoker:setText(self.m_lbBattleBook, "361009")
end

function HeroMainView_v3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroMainView_v3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroMainView_v3_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function HeroMainView_v3_ui:onClickBadge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBadge", pSender, event)
end

function HeroMainView_v3_ui:onKillHeroClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKillHeroClick", pSender, event)
end

function HeroMainView_v3_ui:onSeekHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeekHelpClick", pSender, event)
end

function HeroMainView_v3_ui:onClickRevive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRevive", pSender, event)
end

function HeroMainView_v3_ui:onHeroOfficial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroOfficial", pSender, event)
end

function HeroMainView_v3_ui:onHeroSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroSkin", pSender, event)
end

function HeroMainView_v3_ui:onClickSOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSOK", pSender, event)
end

function HeroMainView_v3_ui:onClickNightPet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNightPet", pSender, event)
end

function HeroMainView_v3_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function HeroMainView_v3_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function HeroMainView_v3_ui:onCloseEquipButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseEquipButtonClick", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip1", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick1", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip2", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick2", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip3", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick3", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip4", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick4", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip5", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick5", pSender, event)
end

function HeroMainView_v3_ui:onClickEquip6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip6", pSender, event)
end

function HeroMainView_v3_ui:onTakeOffClick6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick6", pSender, event)
end

function HeroMainView_v3_ui:onClickNewFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNewFragment", pSender, event)
end

function HeroMainView_v3_ui:onClickFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFragment", pSender, event)
end

function HeroMainView_v3_ui:onClickUseFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseFragment", pSender, event)
end

function HeroMainView_v3_ui:onClickExperience(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExperience", pSender, event)
end

function HeroMainView_v3_ui:onClickTupo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTupo", pSender, event)
end

function HeroMainView_v3_ui:onTalentClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTalentClick", pSender, event)
end

function HeroMainView_v3_ui:onSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillClick", pSender, event)
end

function HeroMainView_v3_ui:onPropertyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPropertyClick", pSender, event)
end

function HeroMainView_v3_ui:onAwakeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwakeClick", pSender, event)
end

function HeroMainView_v3_ui:onBtnPowerListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnPowerListClick", pSender, event)
end

function HeroMainView_v3_ui:onClickStoryButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStoryButton", pSender, event)
end

function HeroMainView_v3_ui:onClickBattleBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBattleBook", pSender, event)
end

return HeroMainView_v3_ui

