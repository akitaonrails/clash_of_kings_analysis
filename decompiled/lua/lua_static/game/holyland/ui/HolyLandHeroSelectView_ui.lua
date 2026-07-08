----------------------------
-- Author: Elex
-- Date: 2025-05-15 Thursday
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
local HolyLandHeroSelectView_ui = class("HolyLandHeroSelectView_ui")

--#ui propertys


--#function
function HolyLandHeroSelectView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandHeroSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HolyLandHeroSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandHeroSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	MarqueeSmoker:setText(self.m_tabLabelAll, "108522")
	MarqueeSmoker:setText(self.m_tabLabelCombat, "128000")
	MarqueeSmoker:setText(self.m_tabLabelDev, "128001")
	MarqueeSmoker:setText(self.m_tabLabelSupport, "128002")
end

function HolyLandHeroSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandHeroSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandHeroSelectView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function HolyLandHeroSelectView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HolyLandHeroSelectView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HolyLandHeroSelectView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HolyLandHeroSelectView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

return HolyLandHeroSelectView_ui

