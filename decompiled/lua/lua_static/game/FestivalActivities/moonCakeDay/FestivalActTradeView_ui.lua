----------------------------
-- Author: Elex
-- Date: 2019-09-03 Tuesday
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
local FestivalActTradeView_ui = class("FestivalActTradeView_ui")

--#ui propertys


--#function
function FestivalActTradeView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActTradeView_ui.new()
	CustomUtility:LoadUi("FestivalActTradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActTradeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTTF, "670017")
	LabelSmoker:setText(self.m_lbTitleReward, "670058")
	LabelSmoker:setText(self.m_lbTitleReward, "670057")
	ButtonSmoker:setText(self.m_JoinBtn, "670017")
end

function FestivalActTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActTradeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActTradeView_ui:onClickStartTrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartTrade", pSender, event)
end

function FestivalActTradeView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActTradeView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActTradeView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function FestivalActTradeView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

function FestivalActTradeView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActTradeView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActTradeView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function FestivalActTradeView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return FestivalActTradeView_ui

