----------------------------
-- Author: Elex
-- Date: 2020-05-27 Wednesday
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
local CiviMiracleDefenceBuildInfoNode_ui = class("CiviMiracleDefenceBuildInfoNode_ui")

--#ui propertys


--#function
function CiviMiracleDefenceBuildInfoNode_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceBuildInfoNode_ui.new()
	CustomUtility:LoadUi("CiviMiracleDefenceBuildInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceBuildInfoNode_ui:initLang()
end

function CiviMiracleDefenceBuildInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceBuildInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleDefenceBuildInfoNode_ui

