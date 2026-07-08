----------------------------
-- Author: Elex
-- Date: 2026-06-05 Friday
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
local NewAllianceBossTrapView_ui = class("NewAllianceBossTrapView_ui")

--#ui propertys


--#function
function NewAllianceBossTrapView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossTrapView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewAllianceBossTrapView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossTrapView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52793269")
	LabelSmoker:setText(self.m_donte, "52793243")
	LabelSmoker:setText(self.m_pLabelTTF66, "52793283")
	LabelSmoker:setText(self.m_pLabelTTF34, "52793244")
	LabelSmoker:setText(self.m_pLabelTTF75, "52793246")
	LabelSmoker:setText(self.m_attributeDesLab, "52793247")
	ButtonSmoker:setText(self.m_donateBtn, "52793269")
	ButtonSmoker:setText(self.m_tab1, "52793252")
	ButtonSmoker:setText(self.m_tab2, "52793253")
end

function NewAllianceBossTrapView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossTrapView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossTrapView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewAllianceBossTrapView_ui:onDonateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateClick", pSender, event)
end

function NewAllianceBossTrapView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function NewAllianceBossTrapView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function NewAllianceBossTrapView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return NewAllianceBossTrapView_ui

