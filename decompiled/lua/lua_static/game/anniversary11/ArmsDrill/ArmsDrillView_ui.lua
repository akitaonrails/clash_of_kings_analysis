----------------------------
-- Author: Elex
-- Date: 2025-12-05 Friday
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
local ArmsDrillView_ui = class("ArmsDrillView_ui")

--#ui propertys


--#function
function ArmsDrillView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrillView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmsDrillView_ui:initLang()
	ButtonSmoker:setText(self.m_btnTen2, "0")
end

function ArmsDrillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ArmsDrillView_ui:onClickAllianceSupport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllianceSupport", pSender, event)
end

function ArmsDrillView_ui:onBtnRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRewardClick", pSender, event)
end

function ArmsDrillView_ui:onBtnDailyRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDailyRewardClick", pSender, event)
end

function ArmsDrillView_ui:onClickNoAtk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNoAtk", pSender, event)
end

function ArmsDrillView_ui:onClickAtk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtk", pSender, event)
end

function ArmsDrillView_ui:onClickRewardLog(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardLog", pSender, event)
end

function ArmsDrillView_ui:onClickBoxReward1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward1", pSender, event)
end

function ArmsDrillView_ui:onClickBoxReward2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward2", pSender, event)
end

function ArmsDrillView_ui:onClickBoxReward3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward3", pSender, event)
end

function ArmsDrillView_ui:onClickBoxReward4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward4", pSender, event)
end

function ArmsDrillView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function ArmsDrillView_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function ArmsDrillView_ui:onBtnAutoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAutoClick", pSender, event)
end

function ArmsDrillView_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function ArmsDrillView_ui:onClickStopAuto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStopAuto", pSender, event)
end

function ArmsDrillView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function ArmsDrillView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmsDrillView_ui

