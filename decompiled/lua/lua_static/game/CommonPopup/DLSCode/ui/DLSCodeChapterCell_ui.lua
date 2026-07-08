----------------------------
-- Author: Elex
-- Date: 2024-11-25 Monday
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
local DLSCodeChapterCell_ui = class("DLSCodeChapterCell_ui")

--#ui propertys


--#function
function DLSCodeChapterCell_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeChapterCell_ui.new()
	CustomUtility:LoadUi("DLSCodeChapterCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeChapterCell_ui:initLang()
end

function DLSCodeChapterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeChapterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DLSCodeChapterCell_ui

