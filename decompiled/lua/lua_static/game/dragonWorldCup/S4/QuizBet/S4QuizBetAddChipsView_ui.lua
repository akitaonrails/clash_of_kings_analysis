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
local S4QuizBetAddChipsView_ui = class("S4QuizBetAddChipsView_ui")

--#ui propertys


--#function
function S4QuizBetAddChipsView_ui:create(owner, viewType, paramTable)
	local ret = S4QuizBetAddChipsView_ui.new()
	CustomUtility:LoadUi("DragonWorldCupS4QuizBetAddChipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4QuizBetAddChipsView_ui:initLang()
	LabelSmoker:setText(self.m_desLabel5, "10200689")
	ButtonSmoker:setText(self.m_btnAdd, "10200690")
end

function S4QuizBetAddChipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4QuizBetAddChipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4QuizBetAddChipsView_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function S4QuizBetAddChipsView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function S4QuizBetAddChipsView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return S4QuizBetAddChipsView_ui

