----------------------------
-- Author: Elex
-- Date: 2022-05-30 Monday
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
local SeaWarDonateView_ui = class("SeaWarDonateView_ui")

--#ui propertys


--#function
function SeaWarDonateView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarDonateView_ui.new()
	CustomUtility:LoadUi("SeaWarDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaWarDonateView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "600056")
	LabelSmoker:setText(self.m_pLabelTTF79, "600056")
	LabelSmoker:setText(self.m_titleTxt, "80000212")
	LabelSmoker:setText(self.m_pLabelTTF47, "52145718")
	ButtonSmoker:setText(self.m_btnMainTab1, "80000213")
	ButtonSmoker:setText(self.m_btnMainTab2, "80000214")
	ButtonSmoker:setText(self.m_btnCancel, "52133117")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function SeaWarDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarDonateView_ui:onClickBtnMainTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMainTab", pSender, event)
end

function SeaWarDonateView_ui:onClickBtnMainTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMainTab", pSender, event)
end

function SeaWarDonateView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function SeaWarDonateView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function SeaWarDonateView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function SeaWarDonateView_ui:onControlButton90(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton90", pSender, event)
end

function SeaWarDonateView_ui:onClickSubBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubBtn", pSender, event)
end

function SeaWarDonateView_ui:onClickSubBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubBtn", pSender, event)
end

function SeaWarDonateView_ui:onClickSubBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubBtn", pSender, event)
end

function SeaWarDonateView_ui:onClickSubBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubBtn", pSender, event)
end

function SeaWarDonateView_ui:onClickSubBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubBtn", pSender, event)
end

function SeaWarDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_donateTV", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_ItemTV", "game.troopsTranningRank.TroopsTranningDonateCell", 1, 3, "TroopsTranningDonateCell")
end

function SeaWarDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaWarDonateView_ui

