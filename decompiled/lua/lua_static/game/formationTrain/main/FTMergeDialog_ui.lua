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
local FTMergeDialog_ui = class("FTMergeDialog_ui")

--#ui propertys


--#function
function FTMergeDialog_ui:create(owner, viewType, paramTable)
	local ret = FTMergeDialog_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FTMergeDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMergeDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelContent, "9711859")
	LabelSmoker:setText(self.m_labelTitle, "9711838")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function FTMergeDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMergeDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMergeDialog_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTMergeDialog_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return FTMergeDialog_ui

