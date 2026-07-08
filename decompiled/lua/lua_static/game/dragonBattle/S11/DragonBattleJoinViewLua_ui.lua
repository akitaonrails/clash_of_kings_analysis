----------------------------
-- Author: Elex
-- Date: 2024-11-22 Friday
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
local DragonBattleJoinViewLua_ui = class("DragonBattleJoinViewLua_ui")

--#ui propertys


--#function
function DragonBattleJoinViewLua_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleJoinViewLua_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleJoinViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleJoinViewLua_ui:initLang()
	LabelSmoker:setText(self.m_rewardTitle, "52525545")
	LabelSmoker:setText(self.m_mySeasonRageLb, "52525664")
	LabelSmoker:setText(self.m_titleTxt, "10200464")
	ButtonSmoker:setText(self.m_s11GrayBtn, "52525448")
	ButtonSmoker:setText(self.m_infoBtn, "140010")
	ButtonSmoker:setText(self.m_signBtn, "52525584")
	ButtonSmoker:setText(self.m_btnSelectTime, "140274")
	ButtonSmoker:setText(self.m_btnGetPrize, "140234")
	MarqueeSmoker:setText(self.m_pLabelR, "52525514")
	MarqueeSmoker:setText(self.m_championLabelPt, "52525540")
	MarqueeSmoker:setText(self.m_pLabelBattleList, "10200375")
	MarqueeSmoker:setText(self.m_pLabelHistory, "52525583")
	MarqueeSmoker:setText(self.m_pLabelRule, "52575103")
	MarqueeSmoker:setText(self.m_pLabelFight, "52525564")
	MarqueeSmoker:setText(self.m_pLabelManage, "52525563")
	MarqueeSmoker:setText(self.m_championLabel, "52525602")
	MarqueeSmoker:setText(self.m_championFenzuLabel, "52525562")
	MarqueeSmoker:setText(self.m_pLabelGuess, "10200468")
	MarqueeSmoker:setText(self.m_pLabelShop, "52525613")
	MarqueeSmoker:setText(self.m_pLabelEmploy, "80000357")
	MarqueeSmoker:setText(self.m_pLabelScheduleBack, "52133210")
	MarqueeSmoker:setText(self.m_pLabelPlayerRank, "52665910")
	MarqueeSmoker:setText(self.m_pLabelGroupStageRank, "52665921")
	MarqueeSmoker:setText(self.m_lbRecord, "52525567")
end

function DragonBattleJoinViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleJoinViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleJoinViewLua_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleJoinViewLua_ui:onBattleRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleRecordClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickRuleDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRuleDes", pSender, event)
end

function DragonBattleJoinViewLua_ui:onBattleRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleRecordClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onFightTypeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFightTypeClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleJoinViewLua_ui:onChampionClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChampionClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickGrayBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGrayBtn", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickAutoSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoSign", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickAutoSignInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoSignInfo", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickS8Fun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickS8Fun", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickSelectTimeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectTimeBtn", pSender, event)
end

function DragonBattleJoinViewLua_ui:onGetPrizeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPrizeClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onBattleListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleListClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onWarRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWarRankClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onRuleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRuleClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onFightListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFightListClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onManageClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onManageClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onChampionClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChampionClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onChampionClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChampionClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onControlClickS8Guess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS8Guess", pSender, event)
end

function DragonBattleJoinViewLua_ui:onControlClickS8Shop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS8Shop", pSender, event)
end

function DragonBattleJoinViewLua_ui:onEmployEnterBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEmployEnterBtnClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onScheduleBackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onScheduleBackClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onPlayerRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayerRankClick", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function DragonBattleJoinViewLua_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DragonBattleJoinViewLua_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DragonBattleJoinViewLua_ui

