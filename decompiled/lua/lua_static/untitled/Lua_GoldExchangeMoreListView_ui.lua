----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local Lua_GoldExchangeMoreListView_ui = class("Lua_GoldExchangeMoreListView_ui")

--#ui propertys


--#function
function Lua_GoldExchangeMoreListView_ui:create(owner, viewType, paramTable)
	local ret = Lua_GoldExchangeMoreListView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Lua_GoldExchangeMoreListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_GoldExchangeMoreListView_ui:initLang()
end

function Lua_GoldExchangeMoreListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_GoldExchangeMoreListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_GoldExchangeMoreListView_ui:onClickCostBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCostBtn", pSender, event)
end

return Lua_GoldExchangeMoreListView_ui

