----------------------------
-- Author: Elex
-- Date: 2025-12-02 Tuesday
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
local PowerFly_ui = class("PowerFly_ui")

--#ui propertys


--#function
function PowerFly_ui:create(owner, viewType, paramTable)
	local ret = PowerFly_ui.new()
	CustomUtility:LoadUi("PowerFly.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PowerFly_ui:initLang()
end

function PowerFly_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PowerFly_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PowerFly_ui

