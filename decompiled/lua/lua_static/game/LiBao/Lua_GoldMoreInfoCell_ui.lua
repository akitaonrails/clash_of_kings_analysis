----------------------------
-- Author: Elex
-- Date: 2019-10-22 Tuesday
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
local Lua_GoldMoreInfoCell_ui = class("Lua_GoldMoreInfoCell_ui")

--#ui propertys


--#function
function Lua_GoldMoreInfoCell_ui:create(owner, viewType, paramTable)
	local ret = Lua_GoldMoreInfoCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("Lua_GoldMoreInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_GoldMoreInfoCell_ui:initLang()
end

function Lua_GoldMoreInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_GoldMoreInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Lua_GoldMoreInfoCell_ui

