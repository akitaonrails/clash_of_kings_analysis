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
local CiviMiracleStarNode_WeiJing_ui = class("CiviMiracleStarNode_WeiJing_ui")

--#ui propertys


--#function
function CiviMiracleStarNode_WeiJing_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleStarNode_WeiJing_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleStarNode_WeiJing.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleStarNode_WeiJing_ui:initLang()
end

function CiviMiracleStarNode_WeiJing_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleStarNode_WeiJing_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleStarNode_WeiJing_ui

