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
local FestivalActEasterEggsCell1_ui = class("FestivalActEasterEggsCell1_ui")

--#ui propertys


--#function
function FestivalActEasterEggsCell1_ui:create(owner, viewType, paramTable)
	local ret = FestivalActEasterEggsCell1_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActEasterEggsCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActEasterEggsCell1_ui:initLang()
	LabelSmoker:setText(self.m_lblNo, "681788")
	ButtonSmoker:setText(self.m_btnHelp, "114045")
	ButtonSmoker:setText(self.m_btnOpen, "114045")
end

function FestivalActEasterEggsCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActEasterEggsCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActEasterEggsCell1_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActEasterEggsCell1_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

return FestivalActEasterEggsCell1_ui

