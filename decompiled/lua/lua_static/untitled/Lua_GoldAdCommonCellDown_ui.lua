----------------------------
-- Author: Elex
-- Date: 2025-04-08 Tuesday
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
local Lua_GoldAdCommonCellDown_ui = class("Lua_GoldAdCommonCellDown_ui")

--#ui propertys


--#function
function Lua_GoldAdCommonCellDown_ui:create(owner, viewType, paramTable)
	local ret = Lua_GoldAdCommonCellDown_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NCCircusLibaoCellDown.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_GoldAdCommonCellDown_ui:initLang()
end

function Lua_GoldAdCommonCellDown_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_GoldAdCommonCellDown_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_GoldAdCommonCellDown_ui:onClickCommonCostBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCommonCostBtn", pSender, event)
end

function Lua_GoldAdCommonCellDown_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function Lua_GoldAdCommonCellDown_ui:onClickSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSub", pSender, event)
end

return Lua_GoldAdCommonCellDown_ui

