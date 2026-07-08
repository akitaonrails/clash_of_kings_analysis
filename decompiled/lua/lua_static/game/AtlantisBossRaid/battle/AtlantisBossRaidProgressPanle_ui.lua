----------------------------
-- Author: Elex
-- Date: 2023-04-24 Monday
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
local AtlantisBossRaidProgressPanle_ui = class("AtlantisBossRaidProgressPanle_ui")

--#ui propertys


--#function
function AtlantisBossRaidProgressPanle_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidProgressPanle_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidProgressPanle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidProgressPanle_ui:initLang()
end

function AtlantisBossRaidProgressPanle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidProgressPanle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidProgressPanle_ui

