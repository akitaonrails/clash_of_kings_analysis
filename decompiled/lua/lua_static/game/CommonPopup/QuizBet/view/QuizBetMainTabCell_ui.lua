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
local QuizBetMainTabCell_ui = class("QuizBetMainTabCell_ui")

--#ui propertys


--#function
function QuizBetMainTabCell_ui:create(owner, viewType, paramTable)
	local ret = QuizBetMainTabCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetMainTabCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetMainTabCell_ui:initLang()
end

function QuizBetMainTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetMainTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuizBetMainTabCell_ui

