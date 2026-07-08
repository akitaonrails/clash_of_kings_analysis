----------------------------
-- Author: Elex
-- Date: 2017-09-07 Thursday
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
local NewEquipMentCreateCell_ui = class("NewEquipMentCreateCell_ui")

--#ui propertys


--#function
function NewEquipMentCreateCell_ui:create(owner, viewType)
	local ret = NewEquipMentCreateCell_ui.new()
	CustomUtility:LoadUi("NewEquipMentCreateCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipMentCreateCell_ui:initLang()
end

function NewEquipMentCreateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipMentCreateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipMentCreateCell_ui

