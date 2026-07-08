----------------------------
-- Author: Elex
-- Date: 2026-06-24 Wednesday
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
local GreenServerCardShowPayView_ui = class("GreenServerCardShowPayView_ui")

--#ui propertys


--#function
function GreenServerCardShowPayView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerCardShowPayView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerCardShowPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerCardShowPayView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "177167")
	LabelSmoker:setText(self.m_des1, "177214")
	LabelSmoker:setText(self.m_des2, "177215")
end

function GreenServerCardShowPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerCardShowPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerCardShowPayView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function GreenServerCardShowPayView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return GreenServerCardShowPayView_ui

