----------------------------
-- Author: Elex
-- Date: 2020-03-31 Tuesday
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
local FestivalActEasterEggsNode_ui = class("FestivalActEasterEggsNode_ui")

--#ui propertys


--#function
function FestivalActEasterEggsNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActEasterEggsNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActEasterEggsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActEasterEggsNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTips, "681797")
end

function FestivalActEasterEggsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActEasterEggsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActEasterEggsNode_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

function FestivalActEasterEggsNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return FestivalActEasterEggsNode_ui

