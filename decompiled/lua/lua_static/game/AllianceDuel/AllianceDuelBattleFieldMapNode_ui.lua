----------------------------
-- Author: Elex
-- Date: 2019-12-12 Thursday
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
local AllianceDuelBattleFieldMapNode_ui = class("AllianceDuelBattleFieldMapNode_ui")

--#ui propertys


--#function
function AllianceDuelBattleFieldMapNode_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelBattleFieldMapNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceDuelBattleFieldMapNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelBattleFieldMapNode_ui:initLang()
end

function AllianceDuelBattleFieldMapNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelBattleFieldMapNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelBattleFieldMapNode_ui

