----------------------------
-- Author: Elex
-- Date: 2025-11-03 Monday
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
local HeroBadgeChangeView_ui = class("HeroBadgeChangeView_ui")

--#ui propertys


--#function
function HeroBadgeChangeView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeChangeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroBadgeChangeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeChangeView_ui:initLang()
	LabelSmoker:setText(self.m_badgeFightDesc, "108553")
	LabelSmoker:setText(self.m_badgelblSpecial, "671772")
	LabelSmoker:setText(self.m_lblPros, "683018")
	LabelSmoker:setText(self.m_pLabelTTF25, "671767")
	LabelSmoker:setText(self.m_titleTxt, "671746")
	ButtonSmoker:setText(self.m_btnDismount, "190009")
	ButtonSmoker:setText(self.m_btnUp, "5000030")
end

function HeroBadgeChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeChangeView_ui:onClickDismount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDismount", pSender, event)
end

function HeroBadgeChangeView_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

function HeroBadgeChangeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return HeroBadgeChangeView_ui

