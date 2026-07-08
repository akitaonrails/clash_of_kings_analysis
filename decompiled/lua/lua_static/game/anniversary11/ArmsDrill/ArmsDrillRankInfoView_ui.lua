----------------------------
-- Author: Elex
-- Date: 2025-07-04 Friday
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
local ArmsDrillRankInfoView_ui = class("ArmsDrillRankInfoView_ui")

--#ui propertys


--#function
function ArmsDrillRankInfoView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRankInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ArmsDrillRankInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillRankInfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelStamp2, "10200544")
	LabelSmoker:setText(self.m_lbTitleName, "175215")
	LabelSmoker:setText(self.m_lbTitleScore, "133114")
	LabelSmoker:setText(self.m_lbTitleIndex, "173331")
	LabelSmoker:setText(self.m_titleTxt, "160694")
end

function ArmsDrillRankInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRankInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillRankInfoView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function ArmsDrillRankInfoView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ArmsDrillRankInfoView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ArmsDrillRankInfoView_ui

