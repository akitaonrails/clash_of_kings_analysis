----------------------------
-- Author: Elex
-- Date: 2026-03-12 Thursday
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
local Lua_LibaoTabGroupView_ui = class("Lua_LibaoTabGroupView_ui")

--#ui propertys


--#function
function Lua_LibaoTabGroupView_ui:create(owner, viewType, paramTable)
	local ret = Lua_LibaoTabGroupView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Lua_LibaoTabGroupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_LibaoTabGroupView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelButtonName, "164952")
end

function Lua_LibaoTabGroupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_LibaoTabGroupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_LibaoTabGroupView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function Lua_LibaoTabGroupView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function Lua_LibaoTabGroupView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function Lua_LibaoTabGroupView_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

function Lua_LibaoTabGroupView_ui:onControlButton9(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton9", pSender, event)
end

function Lua_LibaoTabGroupView_ui:onGoServerShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoServerShop", pSender, event)
end

return Lua_LibaoTabGroupView_ui

