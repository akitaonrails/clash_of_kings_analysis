----------------------------
-- Author: Elex
-- Date: 2025-10-09 Thursday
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
local YuanJunTipViewLua_ui = class("YuanJunTipViewLua_ui")

--#ui propertys


--#function
function YuanJunTipViewLua_ui:create(owner, viewType, paramTable)
	local ret = YuanJunTipViewLua_ui.new()
	CustomUtility:LoadUi("YuanJunTipViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function YuanJunTipViewLua_ui:initLang()
end

function YuanJunTipViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function YuanJunTipViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function YuanJunTipViewLua_ui:onCancelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClick", pSender, event)
end

function YuanJunTipViewLua_ui:onSendClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendClick", pSender, event)
end

function YuanJunTipViewLua_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return YuanJunTipViewLua_ui

