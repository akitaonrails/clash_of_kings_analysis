----------------------------
-- Author: Elex
-- Date: 2020-09-08 Tuesday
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
local HeroLuckDrawRewardHeroView_ui = class("HeroLuckDrawRewardHeroView_ui")

--#ui propertys


--#function
function HeroLuckDrawRewardHeroView_ui:create(owner, viewType, paramTable)
	local ret = HeroLuckDrawRewardHeroView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroLuckDrawRewardHeroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckDrawRewardHeroView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF41, "169846")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function HeroLuckDrawRewardHeroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawRewardHeroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckDrawRewardHeroView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function HeroLuckDrawRewardHeroView_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

return HeroLuckDrawRewardHeroView_ui

