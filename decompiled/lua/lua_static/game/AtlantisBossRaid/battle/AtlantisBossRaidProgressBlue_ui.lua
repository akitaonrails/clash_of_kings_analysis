----------------------------
-- Author: Elex
-- Date: 2023-05-17 Wednesday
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
local AtlantisBossRaidProgressBlue_ui = class("AtlantisBossRaidProgressBlue_ui")

--#ui propertys


--#function
function AtlantisBossRaidProgressBlue_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidProgressBlue_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidProgressBlue.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidProgressBlue_ui:initLang()
end

function AtlantisBossRaidProgressBlue_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidProgressBlue_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidProgressBlue_ui

