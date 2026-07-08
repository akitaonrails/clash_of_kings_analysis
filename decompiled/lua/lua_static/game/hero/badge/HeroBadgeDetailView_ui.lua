----------------------------
-- Author: Elex
-- Date: 2025-10-28 Tuesday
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
local HeroBadgeDetailView_ui = class("HeroBadgeDetailView_ui")

--#ui propertys


--#function
function HeroBadgeDetailView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeDetailView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroBadgeDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeDetailView_ui:initLang()
	LabelSmoker:setText(self.m_badgeFightDesc, "108553")
	LabelSmoker:setText(self.m_badgelblSpecial, "671772")
	LabelSmoker:setText(self.m_lblPros, "683018")
	LabelSmoker:setText(self.m_titleTxt, "671753")
	ButtonSmoker:setText(self.m_btnDismount, "9711857")
	ButtonSmoker:setText(self.m_btnUp, "5000030")
	ButtonSmoker:setText(self.m_btnBreak, "9711887")
end

function HeroBadgeDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeDetailView_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function HeroBadgeDetailView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function HeroBadgeDetailView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function HeroBadgeDetailView_ui:onClickDismount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDismount", pSender, event)
end

function HeroBadgeDetailView_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

function HeroBadgeDetailView_ui:onClickBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreak", pSender, event)
end

function HeroBadgeDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return HeroBadgeDetailView_ui

