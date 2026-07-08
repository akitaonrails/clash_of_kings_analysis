----------------------------
-- Author: Elex
-- Date: 2021-05-24 Monday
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
local S4HistoryRecordCell_ui = class("S4HistoryRecordCell_ui")

--#ui propertys


--#function
function S4HistoryRecordCell_ui:create(owner, viewType, paramTable)
	local ret = S4HistoryRecordCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4HistoryRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4HistoryRecordCell_ui:initLang()
end

function S4HistoryRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4HistoryRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return S4HistoryRecordCell_ui

