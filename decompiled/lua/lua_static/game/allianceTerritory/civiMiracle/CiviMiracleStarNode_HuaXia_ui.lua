----------------------------
-- Author: Elex
-- Date: 2018-07-30 Monday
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
local CiviMiracleStarNode_HuaXia_ui = class("CiviMiracleStarNode_HuaXia_ui")

--#ui propertys


--#function
function CiviMiracleStarNode_HuaXia_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleStarNode_HuaXia_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleStarNode_HuaXia.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleStarNode_HuaXia_ui:initLang()
end

function CiviMiracleStarNode_HuaXia_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleStarNode_HuaXia_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleStarNode_HuaXia_ui

