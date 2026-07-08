----------------------------
-- Author: Elex
-- Date: 2020-03-11 Wednesday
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
local FestivalActJumpScoreNode_ui = class("FestivalActJumpScoreNode_ui")

--#ui propertys


--#function
function FestivalActJumpScoreNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActJumpScoreNode_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActJumpScoreNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActJumpScoreNode_ui:initLang()
	LabelSmoker:setText(self.m_lbText1, "681506")
	LabelSmoker:setText(self.m_lbProTitle, "670477")
	ButtonSmoker:setText(self.m_btn2, "138113")
end

function FestivalActJumpScoreNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActJumpScoreNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActJumpScoreNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActJumpScoreNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActJumpScoreNode_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

function FestivalActJumpScoreNode_ui:onClickBtnDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDesc", pSender, event)
end

return FestivalActJumpScoreNode_ui

