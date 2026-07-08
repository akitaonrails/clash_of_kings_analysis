----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local AllianceLegendSubView_ui = class("AllianceLegendSubView_ui")

--#ui propertys


--#function
function AllianceLegendSubView_ui:create(owner, viewType)
	local ret = AllianceLegendSubView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("AllianceLegendSubView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendSubView_ui:initLang()
	LabelSmoker:setText(self.m_rewardLabel, "160672")
	LabelSmoker:setText(self.m_tipsLabel2, "160662")
	ButtonSmoker:setText(self.m_AbandonBtn, "160658")
	ButtonSmoker:setText(self.m_rewardBtn, "160647")
	ButtonSmoker:setText(self.m_AbandonBtn2, "160658")
	ButtonSmoker:setText(self.m_startBtn, "160645")
	ButtonSmoker:setText(self.m_removeBtn, "115809")
end

function AllianceLegendSubView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendSubView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendSubView_ui:onAbandonBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAbandonBtnClick", pSender, event)
end

function AllianceLegendSubView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function AllianceLegendSubView_ui:onAbandonBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAbandonBtn2Click", pSender, event)
end

function AllianceLegendSubView_ui:onStartBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStartBtnClick", pSender, event)
end

function AllianceLegendSubView_ui:onRemoveBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRemoveBtnClick", pSender, event)
end

return AllianceLegendSubView_ui

