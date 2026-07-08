----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local MonthCardPropertyCell_ui = class("MonthCardPropertyCell_ui")

--#ui propertys


--#function
function MonthCardPropertyCell_ui:create(owner, viewType, paramTable)
	local ret = MonthCardPropertyCell_ui.new()
	CustomUtility:LoadUi("MonthCardPropertyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthCardPropertyCell_ui:initLang()
end

function MonthCardPropertyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardPropertyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MonthCardPropertyCell_ui

