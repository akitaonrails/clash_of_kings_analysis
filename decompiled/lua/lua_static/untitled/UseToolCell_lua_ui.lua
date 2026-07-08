----------------------------
-- Author: Elex
-- Date: 2024-09-13 Friday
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
local UseToolCell_lua_ui = class("UseToolCell_lua_ui")

--#ui propertys


--#function
function UseToolCell_lua_ui:create(owner, viewType, paramTable)
	local ret = UseToolCell_lua_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("UseToolCell_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UseToolCell_lua_ui:initLang()
	ButtonSmoker:setText(self.m_pButtonJump, "683890")
end

function UseToolCell_lua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UseToolCell_lua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UseToolCell_lua_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function UseToolCell_lua_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function UseToolCell_lua_ui:onButtonJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonJump", pSender, event)
end

return UseToolCell_lua_ui

