----------------------------
-- Author: Elex
-- Date: 2021-04-28 Wednesday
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
local ApplyEntryView_ui = class("ApplyEntryView_ui")

--#ui propertys


--#function
function ApplyEntryView_ui:create(owner, viewType, paramTable)
	local ret = ApplyEntryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftApplyEntryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ApplyEntryView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000239")
	LabelSmoker:setText(self.m_text1, "45000240")
	LabelSmoker:setText(self.m_pLabelTTF69, "45000241")
	LabelSmoker:setText(self.m_pLabelTTF70, "45000242")
	LabelSmoker:setText(self.m_pLabelTTF71, "45000243")
	LabelSmoker:setText(self.m_pLabelTTF65, "45000248")
	LabelSmoker:setText(self.m_pLabelTTF66, "45000249")
	LabelSmoker:setText(self.m_pLabelTTF85, "681452")
	LabelSmoker:setText(self.m_pLabelTTF88, "138082")
	ButtonSmoker:setText(self.m_roomBtn1, "45000247")
	ButtonSmoker:setText(self.m_roomBtn2, "45000247")
	ButtonSmoker:setText(self.m_roomBtn3, "45000247")
end

function ApplyEntryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ApplyEntryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ApplyEntryView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ApplyEntryView_ui:onClickRoom1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRoom1", pSender, event)
end

function ApplyEntryView_ui:onClickRoom2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRoom2", pSender, event)
end

function ApplyEntryView_ui:onClickRoom3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRoom3", pSender, event)
end

function ApplyEntryView_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

function ApplyEntryView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

return ApplyEntryView_ui

