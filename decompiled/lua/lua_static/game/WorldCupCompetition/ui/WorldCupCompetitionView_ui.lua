----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local WorldCupCompetitionView_ui = class("WorldCupCompetitionView_ui")

--#ui propertys


--#function
function WorldCupCompetitionView_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionView_ui:initLang()
	LabelSmoker:setText(self.m_mainTitle, "150823")
	ButtonSmoker:setText(self.m_tab1, "150823")
	ButtonSmoker:setText(self.m_tab2, "10200680")
	ButtonSmoker:setText(self.m_tab3, "53171838")
end

function WorldCupCompetitionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return WorldCupCompetitionView_ui

