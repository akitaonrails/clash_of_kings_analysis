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
local Lua_LibaoTabGroupView1_ui = class("Lua_LibaoTabGroupView1_ui")

--#ui propertys


--#function
function Lua_LibaoTabGroupView1_ui:create(owner, viewType, paramTable)
	local ret = Lua_LibaoTabGroupView1_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Lua_LibaoTabGroupView1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_LibaoTabGroupView1_ui:initLang()
end

function Lua_LibaoTabGroupView1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_LibaoTabGroupView1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_LibaoTabGroupView1_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function Lua_LibaoTabGroupView1_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function Lua_LibaoTabGroupView1_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function Lua_LibaoTabGroupView1_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

function Lua_LibaoTabGroupView1_ui:onControlButton9(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton9", pSender, event)
end

return Lua_LibaoTabGroupView1_ui

