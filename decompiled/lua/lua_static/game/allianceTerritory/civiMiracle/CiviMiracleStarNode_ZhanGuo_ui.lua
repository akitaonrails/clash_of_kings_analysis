----------------------------
-- Author: Elex
-- Date: 2018-08-01 Wednesday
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
local CiviMiracleStarNode_ZhanGuo_ui = class("CiviMiracleStarNode_ZhanGuo_ui")

--#ui propertys


--#function
function CiviMiracleStarNode_ZhanGuo_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleStarNode_ZhanGuo_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleStarNode_ZhanGuo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleStarNode_ZhanGuo_ui:initLang()
end

function CiviMiracleStarNode_ZhanGuo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleStarNode_ZhanGuo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleStarNode_ZhanGuo_ui

