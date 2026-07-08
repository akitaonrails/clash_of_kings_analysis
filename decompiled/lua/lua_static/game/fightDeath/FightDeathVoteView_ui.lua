----------------------------
-- Author: Elex
-- Date: 2019-12-23 Monday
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
local FightDeathVoteView_ui = class("FightDeathVoteView_ui")

--#ui propertys


--#function
function FightDeathVoteView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathVoteView_ui.new()
	CustomUtility:LoadUi("FightDeathVoteView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightDeathVoteView_ui:initLang()
	LabelSmoker:setText(self.m_labelDesc1, "9900227")
	LabelSmoker:setText(self.m_labelDesc2, "9900228")
	ButtonSmoker:setText(self.m_btnCancel, "9900226")
	ButtonSmoker:setText(self.m_btnSupport, "9900225")
end

function FightDeathVoteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathVoteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathVoteView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FightDeathVoteView_ui:onClickBtnCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCancel", pSender, event)
end

function FightDeathVoteView_ui:onClickBtnSupport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSupport", pSender, event)
end

return FightDeathVoteView_ui

