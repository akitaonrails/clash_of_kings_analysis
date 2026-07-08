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
local HeroBadgeUpView_ui = class("HeroBadgeUpView_ui")

--#ui propertys


--#function
function HeroBadgeUpView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeUpView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroBadgeUpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeUpView_ui:initLang()
	LabelSmoker:setText(self.m_badgeFightDesc, "108553")
	LabelSmoker:setText(self.m_badgelblSpecial, "671772")
	LabelSmoker:setText(self.m_lblPros, "683018")
	LabelSmoker:setText(self.m_titleTxt, "671747")
	ButtonSmoker:setText(self.m_btnUp, "5000030")
end

function HeroBadgeUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeUpView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function HeroBadgeUpView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function HeroBadgeUpView_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

function HeroBadgeUpView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return HeroBadgeUpView_ui

