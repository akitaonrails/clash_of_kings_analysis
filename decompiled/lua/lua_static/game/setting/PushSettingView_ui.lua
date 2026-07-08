----------------------------
-- Author: Elex
-- Date: 2020-06-12 Friday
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
local PushSettingView_ui = class("PushSettingView_ui")

--#ui propertys


--#function
function PushSettingView_ui:create(owner, viewType, paramTable)
	local ret = PushSettingView_ui.new()
	CustomUtility:LoadUi("PushSettingView_Lua.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PushSettingView_ui:initLang()
end

function PushSettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PushSettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PushSettingView_ui

