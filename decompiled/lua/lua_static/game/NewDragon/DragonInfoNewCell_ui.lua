----------------------------
-- Author: Elex
-- Date: 2018-01-11 Thursday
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
local DragonInfoNewCell_ui = class("DragonInfoNewCell_ui")

--#ui propertys


--#function
function DragonInfoNewCell_ui:create(owner, viewType)
	local ret = DragonInfoNewCell_ui.new()
	CustomUtility:LoadUi("DragonInfoNewCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonInfoNewCell_ui:initLang()
end

function DragonInfoNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonInfoNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonInfoNewCell_ui

