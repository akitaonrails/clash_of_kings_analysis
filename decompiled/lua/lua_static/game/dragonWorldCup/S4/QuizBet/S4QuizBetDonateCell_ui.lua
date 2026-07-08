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
local S4QuizBetDonateCell_ui = class("S4QuizBetDonateCell_ui")

--#ui propertys


--#function
function S4QuizBetDonateCell_ui:create(owner, viewType, paramTable)
	local ret = S4QuizBetDonateCell_ui.new()
	CustomUtility:LoadUi("DragonWorldCupS4QuizBetDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4QuizBetDonateCell_ui:initLang()
end

function S4QuizBetDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4QuizBetDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4QuizBetDonateCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function S4QuizBetDonateCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return S4QuizBetDonateCell_ui

