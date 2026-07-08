----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local ResInfoCell_Lua_ui = class("ResInfoCell_Lua_ui")

--#ui propertys


--#function
function ResInfoCell_Lua_ui:create(owner, viewType, paramTable)
	local ret = ResInfoCell_Lua_ui.new()
	CustomUtility:LoadUi("ResInfoCell_Lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ResInfoCell_Lua_ui:initLang()
end

function ResInfoCell_Lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ResInfoCell_Lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ResInfoCell_Lua_ui

