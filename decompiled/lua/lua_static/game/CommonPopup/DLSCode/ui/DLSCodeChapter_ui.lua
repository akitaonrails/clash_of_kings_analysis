----------------------------
-- Author: Elex
-- Date: 2026-05-21 Thursday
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
local DLSCodeChapter_ui = class("DLSCodeChapter_ui")

--#ui propertys


--#function
function DLSCodeChapter_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeChapter_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DLSCodeChapter.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeChapter_ui:initLang()
	LabelSmoker:setText(self.m_skipLab, "176871")
end

function DLSCodeChapter_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeChapter_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeChapter_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DLSCodeChapter_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function DLSCodeChapter_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function DLSCodeChapter_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function DLSCodeChapter_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function DLSCodeChapter_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function DLSCodeChapter_ui:onChooseToolClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseToolClick", pSender, event)
end

function DLSCodeChapter_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function DLSCodeChapter_ui:onUnLockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnLockClick", pSender, event)
end

function DLSCodeChapter_ui:onSkipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkipClick", pSender, event)
end

function DLSCodeChapter_ui:onAttributeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttributeClick", pSender, event)
end

return DLSCodeChapter_ui

