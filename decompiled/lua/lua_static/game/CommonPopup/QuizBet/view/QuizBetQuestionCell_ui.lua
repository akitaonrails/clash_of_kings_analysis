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
local QuizBetQuestionCell_ui = class("QuizBetQuestionCell_ui")

--#ui propertys


--#function
function QuizBetQuestionCell_ui:create(owner, viewType, paramTable)
	local ret = QuizBetQuestionCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetQuestionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetQuestionCell_ui:initLang()
end

function QuizBetQuestionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetQuestionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuizBetQuestionCell_ui

