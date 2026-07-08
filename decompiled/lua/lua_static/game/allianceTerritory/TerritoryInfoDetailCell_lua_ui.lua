----------------------------
-- Author: Elex
-- Date: 2018-03-20 Tuesday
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
local TerritoryInfoDetailCell_lua_ui = class("TerritoryInfoDetailCell_lua_ui")

--#ui propertys


--#function
function TerritoryInfoDetailCell_lua_ui:create(owner, viewType)
	local ret = TerritoryInfoDetailCell_lua_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TerritoryInfoDetailCell_lua.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritoryInfoDetailCell_lua_ui:initLang()
end

function TerritoryInfoDetailCell_lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritoryInfoDetailCell_lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TerritoryInfoDetailCell_lua_ui

