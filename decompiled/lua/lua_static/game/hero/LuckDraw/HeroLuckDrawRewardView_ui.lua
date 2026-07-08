----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local HeroLuckDrawRewardView_ui = class("HeroLuckDrawRewardView_ui")

--#ui propertys


--#function
function HeroLuckDrawRewardView_ui:create(owner, viewType, paramTable)
	local ret = HeroLuckDrawRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroLuckDrawRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckDrawRewardView_ui:initLang()
	LabelSmoker:setText(self.m_free, "103672")
	LabelSmoker:setText(self.m_drawTitle, "169943")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function HeroLuckDrawRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckDrawRewardView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function HeroLuckDrawRewardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return HeroLuckDrawRewardView_ui

