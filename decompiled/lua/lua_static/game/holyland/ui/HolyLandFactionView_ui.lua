----------------------------
-- Author: Elex
-- Date: 2025-11-13 Thursday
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
local HolyLandFactionView_ui = class("HolyLandFactionView_ui")

--#ui propertys


--#function
function HolyLandFactionView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFactionView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandFactionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFactionView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF75, "53108238")
end

function HolyLandFactionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFactionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandFactionView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function HolyLandFactionView_ui:onChangeFlagClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeFlagClicked", pSender, event)
end

function HolyLandFactionView_ui:onRankingOneRewardBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankingOneRewardBtnClicked", pSender, event)
end

function HolyLandFactionView_ui:onRankingTwoRewardBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankingTwoRewardBtnClicked", pSender, event)
end

function HolyLandFactionView_ui:onRankingThreeRewardBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankingThreeRewardBtnClicked", pSender, event)
end

function HolyLandFactionView_ui:onSelectMembers(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectMembers", pSender, event)
end

function HolyLandFactionView_ui:onSelectPowerRanking(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectPowerRanking", pSender, event)
end

function HolyLandFactionView_ui:onSelectRewards(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectRewards", pSender, event)
end

return HolyLandFactionView_ui

