----------------------------
-- Author: Elex
-- Date: 2026-05-26 Tuesday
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
local GatherMonsterActBoxTipNode_ui = class("GatherMonsterActBoxTipNode_ui")

--#ui propertys


--#function
function GatherMonsterActBoxTipNode_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActBoxTipNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GatherMonsterActBoxTipNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GatherMonsterActBoxTipNode_ui:initLang()
end

function GatherMonsterActBoxTipNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActBoxTipNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GatherMonsterActBoxTipNode_ui

