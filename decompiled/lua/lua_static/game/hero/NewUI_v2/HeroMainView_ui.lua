----------------------------
-- Author: Elex
-- Date: 2021-01-12 Tuesday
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
local HeroMainView_ui = class("HeroMainView_ui")

--#ui propertys


--#function
function HeroMainView_ui:create(owner, viewType, paramTable)
	local ret = HeroMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroMainView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroMainView_ui:initLang()
end

function HeroMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroMainView_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function HeroMainView_ui:onKillHeroClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKillHeroClick", pSender, event)
end

function HeroMainView_ui:onSeekHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeekHelpClick", pSender, event)
end

function HeroMainView_ui:onClickRevive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRevive", pSender, event)
end

function HeroMainView_ui:onHeroOfficial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroOfficial", pSender, event)
end

function HeroMainView_ui:onHeroSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroSkin", pSender, event)
end

function HeroMainView_ui:onClickSOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSOK", pSender, event)
end

function HeroMainView_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function HeroMainView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function HeroMainView_ui:onCloseEquipButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseEquipButtonClick", pSender, event)
end

function HeroMainView_ui:onClickEquip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip1", pSender, event)
end

function HeroMainView_ui:onTakeOffClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick1", pSender, event)
end

function HeroMainView_ui:onClickEquip2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip2", pSender, event)
end

function HeroMainView_ui:onTakeOffClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick2", pSender, event)
end

function HeroMainView_ui:onClickEquip3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip3", pSender, event)
end

function HeroMainView_ui:onTakeOffClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick3", pSender, event)
end

function HeroMainView_ui:onClickEquip4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip4", pSender, event)
end

function HeroMainView_ui:onTakeOffClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick4", pSender, event)
end

function HeroMainView_ui:onClickEquip5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip5", pSender, event)
end

function HeroMainView_ui:onTakeOffClick5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick5", pSender, event)
end

function HeroMainView_ui:onClickEquip6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip6", pSender, event)
end

function HeroMainView_ui:onTakeOffClick6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick6", pSender, event)
end

function HeroMainView_ui:onClickNewFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNewFragment", pSender, event)
end

function HeroMainView_ui:onClickFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFragment", pSender, event)
end

function HeroMainView_ui:onClickUseFragment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseFragment", pSender, event)
end

function HeroMainView_ui:onClickExperience(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExperience", pSender, event)
end

function HeroMainView_ui:onClickTupo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTupo", pSender, event)
end

function HeroMainView_ui:onTalentClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTalentClick", pSender, event)
end

function HeroMainView_ui:onSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillClick", pSender, event)
end

function HeroMainView_ui:onPropertyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPropertyClick", pSender, event)
end

function HeroMainView_ui:onHeroSkinSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroSkinSkillClick", pSender, event)
end

return HeroMainView_ui

