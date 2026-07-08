----------------------------
-- Author: Elex
-- Date: 2023-04-17 Monday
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
local AtlantisBossRaidProgressRed_ui = class("AtlantisBossRaidProgressRed_ui")

--#ui propertys


--#function
function AtlantisBossRaidProgressRed_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidProgressRed_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidProgressRed.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidProgressRed_ui:initLang()
end

function AtlantisBossRaidProgressRed_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidProgressRed_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidProgressRed_ui

