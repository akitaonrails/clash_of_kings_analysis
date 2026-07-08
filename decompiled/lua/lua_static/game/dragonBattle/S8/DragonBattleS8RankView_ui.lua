----------------------------
-- Author: Elex
-- Date: 2023-12-05 Tuesday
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
local DragonBattleS8RankView_ui = class("DragonBattleS8RankView_ui")

--#ui propertys


--#function
function DragonBattleS8RankView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8RankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8RankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8RankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200377")
	LabelSmoker:setText(self.m_subTitle1, "10200396")
	LabelSmoker:setText(self.m_subTitle2, "10200395")
	LabelSmoker:setText(self.m_lbTip, "52630740")
	LabelSmoker:setText(self.m_labelTips, "173342")
	MarqueeSmoker:setText(self.m_pLabelLeader, "52525667")
end

function DragonBattleS8RankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8RankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8RankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8RankView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS8RankView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DragonBattleS8RankView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DragonBattleS8RankView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleS8RankView_ui:onLeaderClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaderClick", pSender, event)
end

return DragonBattleS8RankView_ui

