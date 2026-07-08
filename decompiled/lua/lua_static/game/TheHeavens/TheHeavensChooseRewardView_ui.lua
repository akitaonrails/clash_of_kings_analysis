----------------------------
-- Author: Elex
-- Date: 2024-05-11 Saturday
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
local TheHeavensChooseRewardView_ui = class("TheHeavensChooseRewardView_ui")

--#ui propertys


--#function
function TheHeavensChooseRewardView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensChooseRewardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensChooseRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensChooseRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52027159")
	MarqueeSmoker:setText(self.m_lblRewardDesc, "683840")
end

function TheHeavensChooseRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensChooseRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensChooseRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TheHeavensChooseRewardView_ui

