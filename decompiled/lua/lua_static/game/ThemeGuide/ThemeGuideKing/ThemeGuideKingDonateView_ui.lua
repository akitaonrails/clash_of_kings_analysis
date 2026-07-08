----------------------------
-- Author: Elex
-- Date: 2022-12-19 Monday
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
local ThemeGuideKingDonateView_ui = class("ThemeGuideKingDonateView_ui")

--#ui propertys


--#function
function ThemeGuideKingDonateView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideKingDonateView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideKingDonateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideKingDonateView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "52527230")
	LabelSmoker:setText(self.itemDes, "52527224")
	LabelSmoker:setText(self.m_lbProTitle, "670477")
	ButtonSmoker:setText(self.m_marchBtn, "684611")
end

function ThemeGuideKingDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideKingDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideKingDonateView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function ThemeGuideKingDonateView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function ThemeGuideKingDonateView_ui:onRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRank", pSender, event)
end

function ThemeGuideKingDonateView_ui:onTalkView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTalkView", pSender, event)
end

function ThemeGuideKingDonateView_ui:onClickAssistance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAssistance", pSender, event)
end

return ThemeGuideKingDonateView_ui

