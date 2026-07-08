----------------------------
-- Author: Elex
-- Date: 2019-02-12 Tuesday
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
local WomensDayRwdDisplayView_ui = class("WomensDayRwdDisplayView_ui")

--#ui propertys


--#function
function WomensDayRwdDisplayView_ui:create(owner, viewType, paramTable)
	local ret = WomensDayRwdDisplayView_ui.new()
	CustomUtility:LoadUi("WomensDayRwdDisplayView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WomensDayRwdDisplayView_ui:initLang()
	LabelSmoker:setText(self.m_activityTitleR, "500026")
	LabelSmoker:setText(self.m_activityTitle, "500020")
	LabelSmoker:setText(self.m_pLabelTTF69, "500022")
	LabelSmoker:setText(self.m_titleLabel, "500021")
	LabelSmoker:setText(self.m_titleLabel1, "500025")
	LabelSmoker:setText(self.m_titleLabel2, "500024")
	LabelSmoker:setText(self.m_titleLabel3, "500023")
end

function WomensDayRwdDisplayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayRwdDisplayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WomensDayRwdDisplayView_ui:onProductionClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProductionClick", pSender, event)
end

function WomensDayRwdDisplayView_ui:onRwdsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRwdsClick", pSender, event)
end

function WomensDayRwdDisplayView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView5", "game.activity.WomensDay.WomensDayRwdDisplayCell", 1, 7, "WomensDayRwdDisplayCell")
	TableViewSmoker:createView(self, "m_listTableView4", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 4, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView1", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function WomensDayRwdDisplayView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WomensDayRwdDisplayView_ui

