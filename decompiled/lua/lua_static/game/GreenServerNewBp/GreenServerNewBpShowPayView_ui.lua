----------------------------
-- Author: Elex
-- Date: 2026-04-24 Friday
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
local GreenServerNewBpShowPayView_ui = class("GreenServerNewBpShowPayView_ui")

--#ui propertys


--#function
function GreenServerNewBpShowPayView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewBpShowPayView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerNewBpShowPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerNewBpShowPayView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "177167")
	LabelSmoker:setText(self.m_des1, "177171")
	LabelSmoker:setText(self.m_des2, "177172")
end

function GreenServerNewBpShowPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewBpShowPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerNewBpShowPayView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function GreenServerNewBpShowPayView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return GreenServerNewBpShowPayView_ui

