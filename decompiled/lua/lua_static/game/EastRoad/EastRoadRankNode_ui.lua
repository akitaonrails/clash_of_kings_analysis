----------------------------
-- Author: Elex
-- Date: 2021-06-15 Tuesday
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
local EastRoadRankNode_ui = class("EastRoadRankNode_ui")

--#ui propertys


--#function
function EastRoadRankNode_ui:create(owner, viewType, paramTable)
	local ret = EastRoadRankNode_ui.new()
	CustomUtility:LoadUi("EastRoadRankNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EastRoadRankNode_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "650271")
end

function EastRoadRankNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadRankNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EastRoadRankNode_ui:onClickSwitchSp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitchSp", pSender, event)
end

return EastRoadRankNode_ui

