----------------------------
-- Author: Elex
-- Date: 2022-03-21 Monday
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
local FestivalActWriteLettersNewNode_ui = class("FestivalActWriteLettersNewNode_ui")

--#ui propertys


--#function
function FestivalActWriteLettersNewNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersNewNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActWriteLettersNewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersNewNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "681368")
	ButtonSmoker:setText(self.m_btn1, "681367")
end

function FestivalActWriteLettersNewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersNewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersNewNode_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function FestivalActWriteLettersNewNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActWriteLettersNewNode_ui:onClickLetters(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLetters", pSender, event)
end

return FestivalActWriteLettersNewNode_ui

