----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local NewSuitListCell_ui = class("NewSuitListCell_ui")

--#ui propertys


--#function
function NewSuitListCell_ui:create(owner, viewType, paramTable)
	local ret = NewSuitListCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewSuitListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewSuitListCell_ui:initLang()
end

function NewSuitListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSuitListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewSuitListCell_ui

