----------------------------
-- Author: Elex
-- Date: 2020-08-05 Wednesday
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
local FTMainOneProsNode_ui = class("FTMainOneProsNode_ui")

--#ui propertys


--#function
function FTMainOneProsNode_ui:create(owner, viewType, paramTable)
	local ret = FTMainOneProsNode_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTMainOneProsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMainOneProsNode_ui:initLang()
	LabelSmoker:setText(self.m_lblDetail, "9711854")
	LabelSmoker:setText(self.m_lblTrain, "9711855")
	LabelSmoker:setText(self.m_lblProk1, "9711834")
	LabelSmoker:setText(self.m_lblProk2, "9711835")
	LabelSmoker:setText(self.m_lblProk3, "9711836")
	LabelSmoker:setText(self.m_lblOption, "9711837")
	ButtonSmoker:setText(self.m_btnUnLoad, "9711857")
	ButtonSmoker:setText(self.m_btnChange, "9711858")
	ButtonSmoker:setText(self.m_btnHerit, "9711838")
	ButtonSmoker:setText(self.m_btnLevelUp, "9711839")
end

function FTMainOneProsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainOneProsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMainOneProsNode_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function FTMainOneProsNode_ui:onClickTrain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrain", pSender, event)
end

function FTMainOneProsNode_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTMainOneProsNode_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function FTMainOneProsNode_ui:onClickUnLoad(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnLoad", pSender, event)
end

function FTMainOneProsNode_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

function FTMainOneProsNode_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FTMainOneProsNode_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function FTMainOneProsNode_ui:onClickGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet1", pSender, event)
end

function FTMainOneProsNode_ui:onClickGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet2", pSender, event)
end

function FTMainOneProsNode_ui:onClickHerit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHerit", pSender, event)
end

function FTMainOneProsNode_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

return FTMainOneProsNode_ui

