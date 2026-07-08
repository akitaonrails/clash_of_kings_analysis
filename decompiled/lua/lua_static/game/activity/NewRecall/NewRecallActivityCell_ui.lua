----------------------------
-- Author: Elex
-- Date: 2017-06-14 Wednesday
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
local NewRecallActivityCell_ui = class("NewRecallActivityCell_ui")

--#ui propertys


--#function
function NewRecallActivityCell_ui:create(owner, viewType)
	local ret = NewRecallActivityCell_ui.new()
	CustomUtility:LoadUi("NewRecallActivityCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewRecallActivityCell_ui:initLang()
end

function NewRecallActivityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewRecallActivityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewRecallActivityCell_ui

