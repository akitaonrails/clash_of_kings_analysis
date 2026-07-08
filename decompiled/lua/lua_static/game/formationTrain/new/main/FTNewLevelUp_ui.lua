----------------------------
-- Author: Elex
-- Date: 2020-12-18 Friday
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
local FTNewLevelUp_ui = class("FTNewLevelUp_ui")

--#ui propertys


--#function
function FTNewLevelUp_ui:create(owner, viewType, paramTable)
	local ret = FTNewLevelUp_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewLevelUp.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewLevelUp_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9711839")
	LabelSmoker:setText(self.m_lblProk1, "9711834")
	LabelSmoker:setText(self.m_lblProk2, "9711835")
	LabelSmoker:setText(self.m_lblProk3, "9711836")
	LabelSmoker:setText(self.m_lblOption, "9711837")
	ButtonSmoker:setText(self.m_btnLevelUp, "9711839")
end

function FTNewLevelUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewLevelUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewLevelUp_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTNewLevelUp_ui:onClickGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet1", pSender, event)
end

function FTNewLevelUp_ui:onClickGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet2", pSender, event)
end

function FTNewLevelUp_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

return FTNewLevelUp_ui

