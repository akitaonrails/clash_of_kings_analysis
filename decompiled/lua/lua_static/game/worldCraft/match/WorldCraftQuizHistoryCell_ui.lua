----------------------------
-- Author: Elex
-- Date: 2020-06-22 Monday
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
local WorldCraftQuizHistoryCell_ui = class("WorldCraftQuizHistoryCell_ui")

--#ui propertys


--#function
function WorldCraftQuizHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftQuizHistoryCell_ui.new()
	CustomUtility:LoadUi("WorldCraftQuizHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftQuizHistoryCell_ui:initLang()
	LabelSmoker:setText(self.m_timeTitle, "45000743")
	LabelSmoker:setText(self.m_teamTitle, "45000744")
	LabelSmoker:setText(self.m_statusTitle, "45000745")
end

function WorldCraftQuizHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftQuizHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCraftQuizHistoryCell_ui

