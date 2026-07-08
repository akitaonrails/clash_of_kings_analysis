----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local UseMultySpeedCell_ui = class("UseMultySpeedCell_ui")

--#ui propertys


--#function
function UseMultySpeedCell_ui:create(owner, viewType, paramTable)
	local ret = UseMultySpeedCell_ui.new()
	CustomUtility:LoadUi("UseMultySpeedCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UseMultySpeedCell_ui:initLang()
end

function UseMultySpeedCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UseMultySpeedCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return UseMultySpeedCell_ui

