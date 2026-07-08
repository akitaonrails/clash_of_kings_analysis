----------------------------
-- Author: Elex
-- Date: 2017-11-12 Sunday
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
local FangJianBeiView_Lua_ui = class("FangJianBeiView_Lua_ui")

--#ui propertys


--#function
function FangJianBeiView_Lua_ui:create(owner, viewType)
	local ret = FangJianBeiView_Lua_ui.new()
	CustomUtility:LoadUi("FangJianBeiView_Lua.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FangJianBeiView_Lua_ui:initLang()
end

function FangJianBeiView_Lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FangJianBeiView_Lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FangJianBeiView_Lua_ui

