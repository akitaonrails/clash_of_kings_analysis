----------------------------
-- Author: Elex
-- Date: 2022-11-14 Monday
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
local DragonBattleTeamChooseNode_ui = class("DragonBattleTeamChooseNode_ui")

--#ui propertys


--#function
function DragonBattleTeamChooseNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleTeamChooseNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleTeamChooseNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleTeamChooseNode_ui:initLang()
end

function DragonBattleTeamChooseNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleTeamChooseNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleTeamChooseNode_ui

