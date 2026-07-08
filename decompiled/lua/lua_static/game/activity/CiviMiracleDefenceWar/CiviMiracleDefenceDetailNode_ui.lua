----------------------------
-- Author: Elex
-- Date: 2020-05-26 Tuesday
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
local CiviMiracleDefenceDetailNode_ui = class("CiviMiracleDefenceDetailNode_ui")

--#ui propertys


--#function
function CiviMiracleDefenceDetailNode_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceDetailNode_ui.new()
	CustomUtility:DoRes(200, true)
	CustomUtility:DoRes(302, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceDetailNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceDetailNode_ui:initLang()
end

function CiviMiracleDefenceDetailNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceDetailNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleDefenceDetailNode_ui

