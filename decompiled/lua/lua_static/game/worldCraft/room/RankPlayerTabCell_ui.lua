----------------------------
-- Author: Elex
-- Date: 2021-04-25 Sunday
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
local RankPlayerTabCell_ui = class("RankPlayerTabCell_ui")

--#ui propertys


--#function
function RankPlayerTabCell_ui:create(owner, viewType, paramTable)
	local ret = RankPlayerTabCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRankPlayerTblCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RankPlayerTabCell_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "221125")
end

function RankPlayerTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankPlayerTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankPlayerTabCell_ui:onClickSearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearchBtn", pSender, event)
end

function RankPlayerTabCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function RankPlayerTabCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function RankPlayerTabCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return RankPlayerTabCell_ui

