----------------------------
-- Author: Elex
-- Date: 2019-02-12 Tuesday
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
local DragonTowerRankList_lua_ui = class("DragonTowerRankList_lua_ui")

--#ui propertys


--#function
function DragonTowerRankList_lua_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerRankList_lua_ui.new()
	CustomUtility:LoadUi("DragonTowerRankList_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTowerRankList_lua_ui:initLang()
end

function DragonTowerRankList_lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerRankList_lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTowerRankList_lua_ui:onWeekBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeekBtnClick", pSender, event)
end

function DragonTowerRankList_lua_ui:onHistoryBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHistoryBtnClick", pSender, event)
end

function DragonTowerRankList_lua_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DragonTowerRankList_lua_ui

