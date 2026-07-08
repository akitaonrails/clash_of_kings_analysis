----------------------------
-- Author: Elex
-- Date: 2021-06-30 Wednesday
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
local FestivalLuckyDrawBaseNode_ui = class("FestivalLuckyDrawBaseNode_ui")

--#ui propertys


--#function
function FestivalLuckyDrawBaseNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalLuckyDrawBaseNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalLuckyDrawBaseNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLuckyDrawBaseNode_ui:initLang()
	LabelSmoker:setText(self.m_preLabel, "660042")
	LabelSmoker:setText(self.m_unlockLabel, "152562")
	ButtonSmoker:setText(self.openButton, "660047")
end

function FestivalLuckyDrawBaseNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLuckyDrawBaseNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLuckyDrawBaseNode_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function FestivalLuckyDrawBaseNode_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

function FestivalLuckyDrawBaseNode_ui:onClickTipsBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipsBtn", pSender, event)
end

function FestivalLuckyDrawBaseNode_ui:onClickPreviewBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreviewBtn", pSender, event)
end

function FestivalLuckyDrawBaseNode_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

return FestivalLuckyDrawBaseNode_ui

