----------------------------
-- Author: Elex
-- Date: 2019-10-11 Friday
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
local QueenWorldCupJoinView_ui = class("QueenWorldCupJoinView_ui")

--#ui propertys


--#function
function QueenWorldCupJoinView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupJoinView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupJoinView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupJoinView_ui:initLang()
	LabelSmoker:setText(self.m_lblRankDes, "623405")
	LabelSmoker:setText(self.m_lblAssistDes, "623406")
	ButtonSmoker:setText(self.m_btnGotoSignUp, "623408")
end

function QueenWorldCupJoinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupJoinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupJoinView_ui:onClickRankReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankReward", pSender, event)
end

function QueenWorldCupJoinView_ui:onClickAssistReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAssistReward", pSender, event)
end

function QueenWorldCupJoinView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function QueenWorldCupJoinView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function QueenWorldCupJoinView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function QueenWorldCupJoinView_ui:onClickGotoSignUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoSignUp", pSender, event)
end

function QueenWorldCupJoinView_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

return QueenWorldCupJoinView_ui

