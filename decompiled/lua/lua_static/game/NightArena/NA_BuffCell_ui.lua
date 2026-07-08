----------------------------
-- Author: Elex
-- Date: 2022-03-22 Tuesday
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
local NA_BuffCell_ui = class("NA_BuffCell_ui")

--#ui propertys


--#function
function NA_BuffCell_ui:create(owner, viewType, paramTable)
	local ret = NA_BuffCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NA_BuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_BuffCell_ui:initLang()
end

function NA_BuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_BuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NA_BuffCell_ui

