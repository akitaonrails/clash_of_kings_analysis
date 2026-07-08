----------------------------
-- Author: Elex
-- Date: 2023-10-20 Friday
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
local DragonStatisticsCellLua_ui = class("DragonStatisticsCellLua_ui")

--#ui propertys


--#function
function DragonStatisticsCellLua_ui:create(owner, viewType, paramTable)
	local ret = DragonStatisticsCellLua_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("DragonStatisticsCellLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonStatisticsCellLua_ui:initLang()
end

function DragonStatisticsCellLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonStatisticsCellLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonStatisticsCellLua_ui

