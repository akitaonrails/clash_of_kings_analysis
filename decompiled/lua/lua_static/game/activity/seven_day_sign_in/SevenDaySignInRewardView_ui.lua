----------------------------
-- Author: Elex
-- Date: 2026-06-08 Monday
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
local SevenDaySignInRewardView_ui = class("SevenDaySignInRewardView_ui")

--#ui propertys


--#function
function SevenDaySignInRewardView_ui:create(owner, viewType, paramTable)
	local ret = SevenDaySignInRewardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SevenDaySignInRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDaySignInRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_pButtonRewrd, "101313")
end

function SevenDaySignInRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDaySignInRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDaySignInRewardView_ui:onControlButton10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton10", pSender, event)
end

function SevenDaySignInRewardView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function SevenDaySignInRewardView_ui:onButtonRewrd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonRewrd", pSender, event)
end

function SevenDaySignInRewardView_ui:onButtonShow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonShow", pSender, event)
end

return SevenDaySignInRewardView_ui

