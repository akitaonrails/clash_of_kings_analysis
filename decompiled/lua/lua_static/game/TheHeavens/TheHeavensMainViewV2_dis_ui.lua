----------------------------
-- Author: Elex
-- Date: 2024-03-25 Monday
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
local TheHeavensMainViewV2_dis_ui = class("TheHeavensMainViewV2_dis_ui")

--#ui propertys


--#function
function TheHeavensMainViewV2_dis_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensMainViewV2_dis_ui.new()
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TheHeavensMainViewV2_dis.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensMainViewV2_dis_ui:initLang()
	LabelSmoker:setText(self.m_lblNowLvDes, "52027121")
	LabelSmoker:setText(self.m_lblEffectDes, "52027145")
	LabelSmoker:setText(self.m_lblRewardDes, "52027129")
	LabelSmoker:setText(self.m_lblBuff1, "52027134")
	LabelSmoker:setText(self.m_lblBuff2, "52027135")
	LabelSmoker:setText(self.m_lblStatus2, "52027149")
	LabelSmoker:setText(self.m_lblStatus3, "52027150")
	LabelSmoker:setText(self.m_lbRefresh, "175402")
	LabelSmoker:setText(self.m_lbbaozhang, "683839")
	LabelSmoker:setText(self.m_lbbaozhangdesc, "52027121")
	LabelSmoker:setText(self.m_tanshuo, "670090")
	LabelSmoker:setText(self.m_titleTxt, "52027120")
	LabelSmoker:setText(self.m_lbUp, "670476")
	LabelSmoker:setText(self.m_tansuo, "670090")
	ButtonSmoker:setText(self.m_btnUpgrade, "160004")
	ButtonSmoker:setText(self.m_btnTask, "350243")
	ButtonSmoker:setText(self.m_btnBuyMonthCard, "102148")
	ButtonSmoker:setText(self.m_btnBuy, "102148")
	ButtonSmoker:setText(self.m_btnGetReward, "176036")
	ButtonSmoker:setText(self.m_btnStartExplore, "52027144")
	MarqueeSmoker:setText(self.m_lblMonthCardDes1, "52027142")
	MarqueeSmoker:setText(self.m_lblMonthCardDes2, "52027143")
	MarqueeSmoker:setText(self.m_lblChooseHeroDes, "683841")
end

function TheHeavensMainViewV2_dis_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensMainViewV2_dis_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensMainViewV2_dis_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTask", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onControlButton110(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton110", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onBtnBuyGift(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyGift", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickShowBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowBuff", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickRewardTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardTips", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickHeroInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroInfo", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickBuyMonthCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyMonthCard", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickStartExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartExplore", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onClickHeroInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroInfo", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onSwitch1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onSwitch2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function TheHeavensMainViewV2_dis_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.TheHeavens.TheHeavensLevelCell", 1, 5, "TheHeavensLevelCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.TheHeavens.TheHeavensEffectCell", 1, 5, "TheHeavensEffectCell")
end

function TheHeavensMainViewV2_dis_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensMainViewV2_dis_ui

