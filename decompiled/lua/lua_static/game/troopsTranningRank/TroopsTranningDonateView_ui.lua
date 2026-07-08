----------------------------
-- Author: Elex
-- Date: 2021-06-01 Tuesday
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
local TroopsTranningDonateView_ui = class("TroopsTranningDonateView_ui")

--#ui propertys


--#function
function TroopsTranningDonateView_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningDonateView_ui.new()
	CustomUtility:LoadUi("TroopsTranningDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TroopsTranningDonateView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52095503")
	LabelSmoker:setText(self.m_pLabelTTF47, "52145718")
	ButtonSmoker:setText(self.m_btnCancel, "52133117")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function TroopsTranningDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TroopsTranningDonateView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TroopsTranningDonateView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function TroopsTranningDonateView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TroopsTranningDonateView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function TroopsTranningDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ItemTV", "game.troopsTranningRank.TroopsTranningDonateCell", 1, 3, "TroopsTranningDonateCell")
	TableViewSmoker:createView(self, "m_donateTV", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function TroopsTranningDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TroopsTranningDonateView_ui

