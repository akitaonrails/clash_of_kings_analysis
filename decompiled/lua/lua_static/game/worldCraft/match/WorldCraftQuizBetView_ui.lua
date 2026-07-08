----------------------------
-- Author: Elex
-- Date: 2020-06-19 Friday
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
local WorldCraftQuizBetView_ui = class("WorldCraftQuizBetView_ui")

--#ui propertys


--#function
function WorldCraftQuizBetView_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftQuizBetView_ui.new()
	CustomUtility:LoadUi("WorldCraftQuizBetView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftQuizBetView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "45000737")
	LabelSmoker:setText(self.m_pLabelTTF1, "45000738")
	LabelSmoker:setText(self.m_pLabelTTF2, "45000739")
	LabelSmoker:setText(self.m_winIntro, "45000740")
	LabelSmoker:setText(self.m_loseIntro, "45000741")
	ButtonSmoker:setText(self.m_betBtn, "45000742")
end

function WorldCraftQuizBetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftQuizBetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftQuizBetView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function WorldCraftQuizBetView_ui:onClickBetButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetButton", pSender, event)
end

function WorldCraftQuizBetView_ui:onSelectTeam1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectTeam1", pSender, event)
end

function WorldCraftQuizBetView_ui:onSelectTeam2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectTeam2", pSender, event)
end

return WorldCraftQuizBetView_ui

