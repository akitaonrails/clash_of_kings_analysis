----------------------------
-- Author: Elex
-- Date: 2024-05-30 Thursday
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
local TheHeavensDiscoveryViewV2_ui = class("TheHeavensDiscoveryViewV2_ui")

--#ui propertys


--#function
function TheHeavensDiscoveryViewV2_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensDiscoveryViewV2_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TheHeavensDiscoveryViewV2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensDiscoveryViewV2_ui:initLang()
	LabelSmoker:setText(self.m_lblDifficulty, "169031")
	LabelSmoker:setText(self.m_lblContionDesc, "52027180")
	LabelSmoker:setText(self.m_lblStatus2, "52027149")
	LabelSmoker:setText(self.m_lblStatus3, "52027150")
	LabelSmoker:setText(self.m_lbJiayuan, "52027163")
	LabelSmoker:setText(self.m_lbUp, "670476")
	LabelSmoker:setText(self.m_tansuo, "670090")
	LabelSmoker:setText(self.m_titleTxt, "52027120")
	ButtonSmoker:setText(self.m_btnGetReward, "176036")
	ButtonSmoker:setText(self.m_btnStartExplore, "52027144")
	MarqueeSmoker:setText(self.m_lblMonthCardDes1, "52027142")
	MarqueeSmoker:setText(self.m_lblMonthCardDes2, "52027143")
end

function TheHeavensDiscoveryViewV2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensDiscoveryViewV2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensDiscoveryViewV2_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickMonsterInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMonsterInfo", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickChooseIsland(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseIsland", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickFightLog(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFightLog", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickRefreshPower(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefreshPower", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickStartExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartExplore", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickBuyMonthCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyMonthCard", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickGmGuide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGmGuide", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onSwitch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function TheHeavensDiscoveryViewV2_ui:initTableView()
	TableViewSmoker:createView(self, "m_buffTableView", "game.TheHeavens.TheHeavensEffectCell", 1, 5, "TheHeavensEffectCell")
end

function TheHeavensDiscoveryViewV2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensDiscoveryViewV2_ui

