----------------------------
-- Author: Elex
-- Date: 2024-03-27 Wednesday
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
local HeroBadgeBagView_ui = class("HeroBadgeBagView_ui")

--#ui propertys


--#function
function HeroBadgeBagView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeBagView_ui.new()
	CustomUtility:LoadUi("HeroBadgeBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeBagView_ui:initLang()
	LabelSmoker:setText(self.m_lblTab1, "671768")
	LabelSmoker:setText(self.m_lblTab2, "102004")
	LabelSmoker:setText(self.m_titleTxt, "671750")
end

function HeroBadgeBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeBagView_ui:onClickBadge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBadge", pSender, event)
end

function HeroBadgeBagView_ui:onClickBadgeGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBadgeGem", pSender, event)
end

function HeroBadgeBagView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return HeroBadgeBagView_ui

