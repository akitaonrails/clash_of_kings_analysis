----------------------------
-- Author: Elex
-- Date: 2023-07-10 Monday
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
local FunBuildBtnsView_lua_ui = class("FunBuildBtnsView_lua_ui")

--#ui propertys


--#function
function FunBuildBtnsView_lua_ui:create(owner, viewType, paramTable)
	local ret = FunBuildBtnsView_lua_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FunBuildBtnsView_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FunBuildBtnsView_lua_ui:initLang()
end

function FunBuildBtnsView_lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FunBuildBtnsView_lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FunBuildBtnsView_lua_ui

