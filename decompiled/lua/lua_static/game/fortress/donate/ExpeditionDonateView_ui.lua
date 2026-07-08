----------------------------
-- Author: Elex
-- Date: 2022-06-10 Friday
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
local ExpeditionDonateView_ui = class("ExpeditionDonateView_ui")

--#ui propertys


--#function
function ExpeditionDonateView_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionDonateView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ExpeditionDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ExpeditionDonateView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "250016")
	LabelSmoker:setText(self.m_lblTitle1, "386001")
	LabelSmoker:setText(self.m_lblPoints1, "386002")
	LabelSmoker:setText(self.m_lblPoints2, "386003")
	LabelSmoker:setText(self.m_lblRank, "115823")
	LabelSmoker:setText(self.m_pLabelTTF47, "52145718")
	ButtonSmoker:setText(self.m_btnCancel, "52133117")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function ExpeditionDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExpeditionDonateView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function ExpeditionDonateView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function ExpeditionDonateView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function ExpeditionDonateView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function ExpeditionDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_buffTv", "game.fortress.donate.ExpeditionDonateBuffCell", 1, 5, "ExpeditionDonateBuffCell")
	TableViewSmoker:createView(self, "m_donateTV", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_ItemTV", "game.troopsTranningRank.TroopsTranningDonateCell", 1, 3, "TroopsTranningDonateCell")
end

function ExpeditionDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ExpeditionDonateView_ui

