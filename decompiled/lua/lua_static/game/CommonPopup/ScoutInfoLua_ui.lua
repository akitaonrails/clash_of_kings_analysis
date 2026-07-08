----------------------------
-- Author: Elex
-- Date: 2025-10-11 Saturday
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
local ScoutInfoLua_ui = class("ScoutInfoLua_ui")

--#ui propertys


--#function
function ScoutInfoLua_ui:create(owner, viewType, paramTable)
	local ret = ScoutInfoLua_ui.new()
	CustomUtility:LoadUi("ScoutInfoLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScoutInfoLua_ui:initLang()
end

function ScoutInfoLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScoutInfoLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScoutInfoLua_ui:onMialBtnCilck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMialBtnCilck", pSender, event)
end

function ScoutInfoLua_ui:onClickButtonScout(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButtonScout", pSender, event)
end

return ScoutInfoLua_ui

