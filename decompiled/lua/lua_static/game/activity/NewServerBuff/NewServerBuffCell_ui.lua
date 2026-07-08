----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local NewServerBuffCell_ui = class("NewServerBuffCell_ui")

--#ui propertys


--#function
function NewServerBuffCell_ui:create(owner, viewType, paramTable)
	local ret = NewServerBuffCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewServerBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewServerBuffCell_ui:initLang()
end

function NewServerBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewServerBuffCell_ui

