----------------------------
-- Author: Elex
-- Date: 2023-11-24 Friday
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
local DragonBattleS8GloryRankView_ui = class("DragonBattleS8GloryRankView_ui")

--#ui propertys


--#function
function DragonBattleS8GloryRankView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8GloryRankView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8GloryRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8GloryRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200374")
	LabelSmoker:setText(self.m_lbTip, "52630740")
	ButtonSmoker:setText(self.m_rewardBtn, "171024")
end

function DragonBattleS8GloryRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8GloryRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8GloryRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8GloryRankView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS8GloryRankView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleS8GloryRankView_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return DragonBattleS8GloryRankView_ui

