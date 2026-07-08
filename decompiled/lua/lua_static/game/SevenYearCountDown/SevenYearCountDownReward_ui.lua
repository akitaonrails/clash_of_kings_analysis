----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local SevenYearCountDownReward_ui = class("SevenYearCountDownReward_ui")

--#ui propertys


--#function
function SevenYearCountDownReward_ui:create(owner, viewType, paramTable)
	local ret = SevenYearCountDownReward_ui.new()
	CustomUtility:LoadUi("SevenYearCountDownReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenYearCountDownReward_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "690149")
end

function SevenYearCountDownReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenYearCountDownReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenYearCountDownReward_ui:onBtnClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickReward", pSender, event)
end

function SevenYearCountDownReward_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SevenYearCountDownReward_ui

