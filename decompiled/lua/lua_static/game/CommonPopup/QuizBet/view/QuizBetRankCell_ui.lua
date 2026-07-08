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
local QuizBetRankCell_ui = class("QuizBetRankCell_ui")

--#ui propertys


--#function
function QuizBetRankCell_ui:create(owner, viewType, paramTable)
	local ret = QuizBetRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("QuizBetRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetRankCell_ui:initLang()
end

function QuizBetRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuizBetRankCell_ui

