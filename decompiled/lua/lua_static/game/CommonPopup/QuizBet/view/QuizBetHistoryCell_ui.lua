----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local QuizBetHistoryCell_ui = class("QuizBetHistoryCell_ui")

--#ui propertys


--#function
function QuizBetHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = QuizBetHistoryCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetHistoryCell_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle2, "9711101")
end

function QuizBetHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuizBetHistoryCell_ui

