----------------------------
-- Author: Elex
-- Date: 2020-06-04 Thursday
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
local HistoryCell_ui = class("HistoryCell_ui")

--#ui propertys


--#function
function HistoryCell_ui:create(owner, viewType, paramTable)
	local ret = HistoryCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HistoryCell_ui:initLang()
	LabelSmoker:setText(self.m_text1, "45000339")
	LabelSmoker:setText(self.m_text2, "45000339")
end

function HistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HistoryCell_ui

