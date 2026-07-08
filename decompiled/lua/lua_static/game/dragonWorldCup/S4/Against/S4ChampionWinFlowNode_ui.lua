----------------------------
-- Author: Elex
-- Date: 2021-03-16 Tuesday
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
local S4ChampionWinFlowNode_ui = class("S4ChampionWinFlowNode_ui")

--#ui propertys


--#function
function S4ChampionWinFlowNode_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionWinFlowNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionWinFlowNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ChampionWinFlowNode_ui:initLang()
end

function S4ChampionWinFlowNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionWinFlowNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return S4ChampionWinFlowNode_ui

