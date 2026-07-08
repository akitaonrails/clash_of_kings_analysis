----------------------------
-- Author: Elex
-- Date: 2024-11-07 Thursday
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
local DragonBattleS12GroupStageRankingView_ui = class("DragonBattleS12GroupStageRankingView_ui")

--#ui propertys


--#function
function DragonBattleS12GroupStageRankingView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS12GroupStageRankingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS12GroupStageRankingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS12GroupStageRankingView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52665921")
	LabelSmoker:setText(self.m_subTitle1, "52665915")
	LabelSmoker:setText(self.m_subTitle2, "52665929")
	LabelSmoker:setText(self.m_pLabelTTF521, "52665954")
	LabelSmoker:setText(self.m_pLabelTTF522, "102161")
	LabelSmoker:setText(self.m_pLabelTTF523, "623995")
	LabelSmoker:setText(self.m_pLabelTTF524, "10200477")
	LabelSmoker:setText(self.m_pLabelTTF525, "160672")
	LabelSmoker:setText(self.m_lbAlliance, "102161")
	LabelSmoker:setText(self.m_lbWin, "623995")
	LabelSmoker:setText(self.m_lbScore, "10200477")
	LabelSmoker:setText(self.m_lbIntegral, "160672")
	LabelSmoker:setText(self.m_lbTip, "52665698")
end

function DragonBattleS12GroupStageRankingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS12GroupStageRankingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS12GroupStageRankingView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS12GroupStageRankingView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS12GroupStageRankingView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DragonBattleS12GroupStageRankingView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DragonBattleS12GroupStageRankingView_ui:onBtnRightHint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRightHint", pSender, event)
end

return DragonBattleS12GroupStageRankingView_ui

