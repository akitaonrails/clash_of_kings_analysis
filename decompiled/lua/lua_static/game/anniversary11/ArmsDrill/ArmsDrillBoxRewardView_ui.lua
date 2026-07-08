----------------------------
-- Author: Elex
-- Date: 2025-06-17 Tuesday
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
local ArmsDrillBoxRewardView_ui = class("ArmsDrillBoxRewardView_ui")

--#ui propertys


--#function
function ArmsDrillBoxRewardView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillBoxRewardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ArmsDrillBoxRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillBoxRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function ArmsDrillBoxRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillBoxRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillBoxRewardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return ArmsDrillBoxRewardView_ui

