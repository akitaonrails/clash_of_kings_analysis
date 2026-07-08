----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local FestivalActWriteLettersNode_ui = class("FestivalActWriteLettersNode_ui")

--#ui propertys


--#function
function FestivalActWriteLettersNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActWriteLettersNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "681368")
	ButtonSmoker:setText(self.m_btn1, "681367")
end

function FestivalActWriteLettersNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersNode_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function FestivalActWriteLettersNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActWriteLettersNode_ui:onClickLetters(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLetters", pSender, event)
end

return FestivalActWriteLettersNode_ui

