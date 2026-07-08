----------------------------
-- Author: Elex
-- Date: 2026-05-09 Saturday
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
local ChapterTasksCell_ui = class("ChapterTasksCell_ui")

--#ui propertys


--#function
function ChapterTasksCell_ui:create(owner, viewType, paramTable)
	local ret = ChapterTasksCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(888, true)
	CustomUtility:LoadUi("ChapterTasksCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterTasksCell_ui:initLang()
end

function ChapterTasksCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterTasksCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterTasksCell_ui:onBtnGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoClick", pSender, event)
end

return ChapterTasksCell_ui

