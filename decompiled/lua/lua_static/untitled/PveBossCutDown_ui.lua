----------------------------
-- Author: Elex
-- Date: 2023-05-04 Thursday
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
local PveBossCutDown_ui = class("PveBossCutDown_ui")

--#ui propertys


--#function
function PveBossCutDown_ui:create(owner, viewType, paramTable)
	local ret = PveBossCutDown_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveBossCutDown.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBossCutDown_ui:initLang()
end

function PveBossCutDown_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBossCutDown_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveBossCutDown_ui

