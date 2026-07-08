----------------------------
-- Author: Elex
-- Date: 2020-04-14 Tuesday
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
local FestivalActJumpScoreNode1_ui = class("FestivalActJumpScoreNode1_ui")

--#ui propertys


--#function
function FestivalActJumpScoreNode1_ui:create(owner, viewType, paramTable)
	local ret = FestivalActJumpScoreNode1_ui.new()
	CustomUtility:LoadUi("FestivalActJumpScoreNode1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActJumpScoreNode1_ui:initLang()
	LabelSmoker:setText(self.m_lbProTitle, "670477")
	ButtonSmoker:setText(self.m_btn3, "670846")
	ButtonSmoker:setText(self.m_btn2, "670845")
end

function FestivalActJumpScoreNode1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActJumpScoreNode1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActJumpScoreNode1_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActJumpScoreNode1_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActJumpScoreNode1_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return FestivalActJumpScoreNode1_ui

