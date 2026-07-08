----------------------------
-- Author: Elex
-- Date: 2017-08-28 Monday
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
local NewEquipMentCreateColorCell_ui = class("NewEquipMentCreateColorCell_ui")

--#ui propertys


--#function
function NewEquipMentCreateColorCell_ui:create(owner, viewType)
	local ret = NewEquipMentCreateColorCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("NewEquipMentCreateColorCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipMentCreateColorCell_ui:initLang()
end

function NewEquipMentCreateColorCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipMentCreateColorCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipMentCreateColorCell_ui

