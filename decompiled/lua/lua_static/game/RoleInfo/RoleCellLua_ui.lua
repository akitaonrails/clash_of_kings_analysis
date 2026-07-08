----------------------------
-- Author: Elex
-- Date: 2023-02-07 Tuesday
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
local RoleCellLua_ui = class("RoleCellLua_ui")

--#ui propertys


--#function
function RoleCellLua_ui:create(owner, viewType, paramTable)
	local ret = RoleCellLua_ui.new()
	CustomUtility:LoadUi("RoleCellLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleCellLua_ui:initLang()
	ButtonSmoker:setText(self.m_btnHistory, "671113")
end

function RoleCellLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleCellLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleCellLua_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function RoleCellLua_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

return RoleCellLua_ui

