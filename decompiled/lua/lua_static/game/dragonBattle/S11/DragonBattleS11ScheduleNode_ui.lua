----------------------------
-- Author: Elex
-- Date: 2023-11-09 Thursday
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
local DragonBattleS11ScheduleNode_ui = class("DragonBattleS11ScheduleNode_ui")

--#ui propertys


--#function
function DragonBattleS11ScheduleNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ScheduleNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ScheduleNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11ScheduleNode_ui:initLang()
end

function DragonBattleS11ScheduleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ScheduleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ScheduleNode_ui:onClickScheduleBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickScheduleBtn", pSender, event)
end

return DragonBattleS11ScheduleNode_ui

