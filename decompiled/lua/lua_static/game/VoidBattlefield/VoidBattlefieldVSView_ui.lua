----------------------------
-- Author: Elex
-- Date: 2019-01-29 Tuesday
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
local VoidBattlefieldVSView_ui = class("VoidBattlefieldVSView_ui")

--#ui propertys


--#function
function VoidBattlefieldVSView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldVSView_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("VoidBattlefieldVSView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldVSView_ui:initLang()
end

function VoidBattlefieldVSView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldVSView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldVSView_ui

