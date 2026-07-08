----------------------------
-- Author: Elex
-- Date: 2020-10-28 Wednesday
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
local RestraintView_ui = class("RestraintView_ui")

--#ui propertys


--#function
function RestraintView_ui:create(owner, viewType, paramTable)
	local ret = RestraintView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("RestraintView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RestraintView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "10300057")
	LabelSmoker:setText(self.m_lblTotal, "165822")
	LabelSmoker:setText(self.m_lblSuit, "190010")
	LabelSmoker:setText(self.m_pLabelTTF9, "6000109")
	LabelSmoker:setText(self.m_pLabelTTF_1, "164440")
	LabelSmoker:setText(self.m_pLabelTTF7, "6000110")
	LabelSmoker:setText(self.m_pLabelTTF_10, "6000112")
	LabelSmoker:setText(self.m_pLabelTTF7_1, "6000109")
	LabelSmoker:setText(self.m_pLabelTTF7_2, "6000111")
	LabelSmoker:setText(self.m_pLabelTTF8_1, "6000110")
	LabelSmoker:setText(self.m_pLabelTTF_2_1, "164439")
	LabelSmoker:setText(self.m_pLabelTTF_3_1, "164440")
	MarqueeSmoker:setText(self.m_pLabelTTF_2, "164440")
	MarqueeSmoker:setText(self.m_pLabelTTF_3, "164439")
	MarqueeSmoker:setText(self.m_pLabelTTF_4, "164443")
	MarqueeSmoker:setText(self.m_pLabelTTF_5, "164444")
	MarqueeSmoker:setText(self.m_pLabelTTF_6, "164441")
	MarqueeSmoker:setText(self.m_pLabelTTF_7, "164442")
	MarqueeSmoker:setText(self.m_pLabelTTF_8, "164446")
	MarqueeSmoker:setText(self.m_pLabelTTF_9, "164445")
	MarqueeSmoker:setText(self.m_pLabelTTF_1_1, "164440")
	MarqueeSmoker:setText(self.m_pLabelTTF_1_2, "164446")
	MarqueeSmoker:setText(self.m_pLabelTTF_1_3, "164444")
	MarqueeSmoker:setText(self.m_pLabelTTF_4_1, "164443")
	MarqueeSmoker:setText(self.m_pLabelTTF_5_1, "164444")
	MarqueeSmoker:setText(self.m_pLabelTTF_7_1, "164442")
	MarqueeSmoker:setText(self.m_pLabelTTF_6_1, "164441")
	MarqueeSmoker:setText(self.m_pLabelTTF_8_1, "164446")
	MarqueeSmoker:setText(self.m_pLabelTTF_9_1, "164445")
	MarqueeSmoker:setText(self.m_pLabelTTF_10_1, "6000113")
	MarqueeSmoker:setText(self.m_pLabelTTF_10_2, "6000114")
end

function RestraintView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RestraintView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RestraintView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function RestraintView_ui:onClickBase(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBase", pSender, event)
end

function RestraintView_ui:onClickAdvanced(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvanced", pSender, event)
end

function RestraintView_ui:onClickExplFront(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplFront", pSender, event)
end

function RestraintView_ui:onClickExplOut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplOut", pSender, event)
end

function RestraintView_ui:onClickExplFront(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplFront", pSender, event)
end

function RestraintView_ui:onClickExplDefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplDefine", pSender, event)
end

function RestraintView_ui:onClickExplOut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplOut", pSender, event)
end

return RestraintView_ui

