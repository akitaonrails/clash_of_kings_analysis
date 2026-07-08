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
local HeroBadgeFilterView_ui = class("HeroBadgeFilterView_ui")

--#ui propertys


--#function
function HeroBadgeFilterView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeFilterView_ui.new()
	CustomUtility:LoadUi("HeroBadgeFilterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeFilterView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "115014")
	LabelSmoker:setText(self.m_lblTitleColor, "221054")
	LabelSmoker:setText(self.m_lblcolor1, "41576295")
	LabelSmoker:setText(self.m_lblcolor2, "41576294")
	LabelSmoker:setText(self.m_lblcolor3, "41576293")
	LabelSmoker:setText(self.m_lblcolor4, "41576292")
	LabelSmoker:setText(self.m_lblcolor5, "41576291")
	LabelSmoker:setText(self.m_lblcolor6, "41576291")
	LabelSmoker:setText(self.m_lblTitleStar, "671754")
	LabelSmoker:setText(self.m_lblTitleSpecial, "671755")
	LabelSmoker:setText(self.m_lblspecial1, "682370")
	LabelSmoker:setText(self.m_lblspecial2, "682329")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
	ButtonSmoker:setText(self.m_btnClear, "132247")
end

function HeroBadgeFilterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeFilterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeFilterView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function HeroBadgeFilterView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function HeroBadgeFilterView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

function HeroBadgeFilterView_ui:onClickSpecial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpecial", pSender, event)
end

function HeroBadgeFilterView_ui:onClickSpecial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpecial", pSender, event)
end

return HeroBadgeFilterView_ui

