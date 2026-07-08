----------------------------
-- Author: Elex
-- Date: 2020-03-16 Monday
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
local FightDeathReadyView_ui = class("FightDeathReadyView_ui")

--#ui propertys


--#function
function FightDeathReadyView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathReadyView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FightDeathReadyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightDeathReadyView_ui:initLang()
	LabelSmoker:setText(self.m_label31, "9900219")
	LabelSmoker:setText(self.m_label32, "9900220")
	LabelSmoker:setText(self.m_label33, "9900221")
	LabelSmoker:setText(self.m_label34, "9900222")
	LabelSmoker:setText(self.m_label41, "9900223")
	ButtonSmoker:setText(self.m_btnVote1, "9900225")
	ButtonSmoker:setText(self.m_btnVote2, "9900225")
	ButtonSmoker:setText(self.m_btnFinish, "9900229")
	ButtonSmoker:setText(self.m_btnEdit, "9900230")
end

function FightDeathReadyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathReadyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathReadyView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FightDeathReadyView_ui:onClickBtnVoteList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVoteList", pSender, event)
end

function FightDeathReadyView_ui:onClickBtnVote1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVote1", pSender, event)
end

function FightDeathReadyView_ui:onClickBtnVote2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVote2", pSender, event)
end

function FightDeathReadyView_ui:onClickBtnFinish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFinish", pSender, event)
end

function FightDeathReadyView_ui:onClickBtnEdit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnEdit", pSender, event)
end

return FightDeathReadyView_ui

