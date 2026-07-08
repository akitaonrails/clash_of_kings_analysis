----------------------------
-- Author: Elex
-- Date: 2020-06-29 Monday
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
local FestivalActPuzzleNode_ui = class("FestivalActPuzzleNode_ui")

--#ui propertys


--#function
function FestivalActPuzzleNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActPuzzleNode_ui.new()
	CustomUtility:LoadUi("FestivalActPuzzleNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActPuzzleNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "670942")
	ButtonSmoker:setText(self.m_btn2, "670944")
end

function FestivalActPuzzleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActPuzzleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActPuzzleNode_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function FestivalActPuzzleNode_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return FestivalActPuzzleNode_ui

