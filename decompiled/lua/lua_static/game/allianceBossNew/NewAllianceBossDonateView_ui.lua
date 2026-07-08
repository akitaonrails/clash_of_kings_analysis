----------------------------
-- Author: Elex
-- Date: 2026-04-08 Wednesday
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
local NewAllianceBossDonateView_ui = class("NewAllianceBossDonateView_ui")

--#ui propertys


--#function
function NewAllianceBossDonateView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossDonateView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewAllianceBossDonateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossDonateView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52793269")
	ButtonSmoker:setText(self.m_donateBtn, "52793269")
end

function NewAllianceBossDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossDonateView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewAllianceBossDonateView_ui:onDonateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateClick", pSender, event)
end

function NewAllianceBossDonateView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function NewAllianceBossDonateView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return NewAllianceBossDonateView_ui

