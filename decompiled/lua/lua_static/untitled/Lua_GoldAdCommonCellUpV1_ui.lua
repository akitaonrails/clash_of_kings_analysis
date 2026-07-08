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
local Lua_GoldAdCommonCellUpV1_ui = class("Lua_GoldAdCommonCellUpV1_ui")

--#ui propertys


--#function
function Lua_GoldAdCommonCellUpV1_ui:create(owner, viewType, paramTable)
	local ret = Lua_GoldAdCommonCellUpV1_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCCircusLibaoCellUp.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Lua_GoldAdCommonCellUpV1_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "102162")
end

function Lua_GoldAdCommonCellUpV1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Lua_GoldAdCommonCellUpV1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Lua_GoldAdCommonCellUpV1_ui:onClickCostBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCostBtn", pSender, event)
end

function Lua_GoldAdCommonCellUpV1_ui:onClickPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreview", pSender, event)
end

function Lua_GoldAdCommonCellUpV1_ui:onClickBtnMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMore", pSender, event)
end

return Lua_GoldAdCommonCellUpV1_ui

