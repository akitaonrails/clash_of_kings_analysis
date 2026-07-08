----------------------------
-- Author: Elex
-- Date: 2020-07-08 Wednesday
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
local FTBreakAllView_ui = class("FTBreakAllView_ui")

--#ui propertys


--#function
function FTBreakAllView_ui:create(owner, viewType, paramTable)
	local ret = FTBreakAllView_ui.new()
	CustomUtility:LoadUi("FTBreakAllView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTBreakAllView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9711882")
	LabelSmoker:setText(self.m_lblContent, "9711901")
	ButtonSmoker:setText(self.m_btnClear, "9711882")
	ButtonSmoker:setText(self.m_btnFilter, "9712327")
end

function FTBreakAllView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBreakAllView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBreakAllView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTBreakAllView_ui:onClickBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreak", pSender, event)
end

function FTBreakAllView_ui:onClickFilterBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilterBreak", pSender, event)
end

return FTBreakAllView_ui

