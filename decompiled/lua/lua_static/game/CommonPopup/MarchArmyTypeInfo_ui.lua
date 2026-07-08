----------------------------
-- Author: Elex
-- Date: 2021-08-05 Thursday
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
local MarchArmyTypeInfo_ui = class("MarchArmyTypeInfo_ui")

--#ui propertys


--#function
function MarchArmyTypeInfo_ui:create(owner, viewType, paramTable)
	local ret = MarchArmyTypeInfo_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MarchArmyTypeInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MarchArmyTypeInfo_ui:initLang()
end

function MarchArmyTypeInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MarchArmyTypeInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MarchArmyTypeInfo_ui

