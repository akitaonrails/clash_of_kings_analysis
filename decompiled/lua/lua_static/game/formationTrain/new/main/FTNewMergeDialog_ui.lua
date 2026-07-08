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
local FTNewMergeDialog_ui = class("FTNewMergeDialog_ui")

--#ui propertys


--#function
function FTNewMergeDialog_ui:create(owner, viewType, paramTable)
	local ret = FTNewMergeDialog_ui.new()
	CustomUtility:LoadUi("FTNewMergeDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewMergeDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelContent, "9711859")
	LabelSmoker:setText(self.m_labelTitle, "9711838")
	LabelSmoker:setText(self.m_tipTitle, "660980")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function FTNewMergeDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewMergeDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewMergeDialog_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTNewMergeDialog_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function FTNewMergeDialog_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

return FTNewMergeDialog_ui

