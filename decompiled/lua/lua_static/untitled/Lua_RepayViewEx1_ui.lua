----------------------------
-- Author: Elex
-- Date: 2026-03-27 Friday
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
local Lua_RepayViewEx1_ui = class("Lua_RepayViewEx1_ui")

--#ui propertys


--#function
function Lua_RepayViewEx1_ui:create(owner, viewType, paramTable)
	local ret = Lua_RepayViewEx1_ui.new()
	CustomUtility:LoadUi("Lua_RepayViewEx1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_RepayViewEx1_ui:initLang()
end

function Lua_RepayViewEx1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_RepayViewEx1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_RepayViewEx1_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function Lua_RepayViewEx1_ui:onClickRankList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankList", pSender, event)
end

function Lua_RepayViewEx1_ui:onClickRankListRechargeLegend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankListRechargeLegend", pSender, event)
end

function Lua_RepayViewEx1_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function Lua_RepayViewEx1_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

return Lua_RepayViewEx1_ui

