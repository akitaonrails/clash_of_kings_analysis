----------------------------
-- Author: Elex
-- Date: 2026-04-17 Friday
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
local TerritoryInfoDetailView_lua_ui = class("TerritoryInfoDetailView_lua_ui")

--#ui propertys


--#function
function TerritoryInfoDetailView_lua_ui:create(owner, viewType, paramTable)
	local ret = TerritoryInfoDetailView_lua_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TerritoryInfoDetailView_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritoryInfoDetailView_lua_ui:initLang()
end

function TerritoryInfoDetailView_lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritoryInfoDetailView_lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritoryInfoDetailView_lua_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TerritoryInfoDetailView_lua_ui:onWithdrawClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWithdrawClick", pSender, event)
end

function TerritoryInfoDetailView_lua_ui:onCancelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClick", pSender, event)
end

return TerritoryInfoDetailView_lua_ui

