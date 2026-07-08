----------------------------
-- Author: Elex
-- Date: 2019-06-24 Monday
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
local NewEquipLongjingCell_ui = class("NewEquipLongjingCell_ui")

--#ui propertys


--#function
function NewEquipLongjingCell_ui:create(owner, viewType, paramTable)
	local ret = NewEquipLongjingCell_ui.new()
	CustomUtility:LoadUi("NewEquipLongjingCell_Lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipLongjingCell_ui:initLang()
end

function NewEquipLongjingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipLongjingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipLongjingCell_ui

