----------------------------
-- Author: Elex
-- Date: 2020-01-14 Tuesday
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
local FestivalActBallloonWarNode_ui = class("FestivalActBallloonWarNode_ui")

--#ui propertys


--#function
function FestivalActBallloonWarNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActBallloonWarNode_ui.new()
	CustomUtility:LoadUi("FestivalActBallloonWarNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActBallloonWarNode_ui:initLang()
	LabelSmoker:setText(self.m_shareTimeLabel, "670477")
	ButtonSmoker:setText(self.m_setBtn, "670466")
	ButtonSmoker:setText(self.m_helpBtn, "110226")
	ButtonSmoker:setText(self.m_myBallBtn, "670471")
end

function FestivalActBallloonWarNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActBallloonWarNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActBallloonWarNode_ui:onClickSetBall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetBall", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickMyBall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyBall", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickResetAward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResetAward", pSender, event)
end

function FestivalActBallloonWarNode_ui:onClickItemAward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemAward", pSender, event)
end

return FestivalActBallloonWarNode_ui

