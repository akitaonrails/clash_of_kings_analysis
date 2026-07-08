----------------------------
-- Author: Elex
-- Date: 2018-11-27 Tuesday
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
local NewSelectInNCell_ui = class("NewSelectInNCell_ui")

--#ui propertys


--#function
function NewSelectInNCell_ui:create(owner, viewType, paramTable)
	local ret = NewSelectInNCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("NewSelectInNCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewSelectInNCell_ui:initLang()
end

function NewSelectInNCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSelectInNCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewSelectInNCell_ui

