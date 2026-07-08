----------------------------
-- Author: Elex
-- Date: 2017-09-25 Monday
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
local NewEquipDrawView_ui = class("NewEquipDrawView_ui")

--#ui propertys


--#function
function NewEquipDrawView_ui:create(owner, viewType)
	local ret = NewEquipDrawView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("NewEquipDrawView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipDrawView_ui:initLang()
end

function NewEquipDrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipDrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipDrawView_ui

