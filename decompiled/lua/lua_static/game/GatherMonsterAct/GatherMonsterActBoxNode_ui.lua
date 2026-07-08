----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local GatherMonsterActBoxNode_ui = class("GatherMonsterActBoxNode_ui")

--#ui propertys


--#function
function GatherMonsterActBoxNode_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActBoxNode_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("GatherMonsterActBoxNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GatherMonsterActBoxNode_ui:initLang()
end

function GatherMonsterActBoxNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActBoxNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GatherMonsterActBoxNode_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return GatherMonsterActBoxNode_ui

