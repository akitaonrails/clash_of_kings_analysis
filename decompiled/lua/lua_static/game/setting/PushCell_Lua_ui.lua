----------------------------
-- Author: Elex
-- Date: 2020-06-15 Monday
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
local PushCell_Lua_ui = class("PushCell_Lua_ui")

--#ui propertys


--#function
function PushCell_Lua_ui:create(owner, viewType, paramTable)
	local ret = PushCell_Lua_ui.new()
	CustomUtility:LoadUi("PushCell_Lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PushCell_Lua_ui:initLang()
end

function PushCell_Lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PushCell_Lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PushCell_Lua_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.setting.PushSubCell", 1, 4, "PushSubCell")
end

function PushCell_Lua_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PushCell_Lua_ui

