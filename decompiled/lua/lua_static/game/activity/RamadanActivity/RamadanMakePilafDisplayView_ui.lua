----------------------------
-- Author: Elex
-- Date: 2025-10-21 Tuesday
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
local RamadanMakePilafDisplayView_ui = class("RamadanMakePilafDisplayView_ui")

--#ui propertys


--#function
function RamadanMakePilafDisplayView_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafDisplayView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanMakePilafDisplayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanMakePilafDisplayView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF69, "650032")
	LabelSmoker:setText(self.m_descLabel, "650033")
	LabelSmoker:setText(self.m_titleLabel1, "500025")
	LabelSmoker:setText(self.m_titleLabel2, "500024")
	LabelSmoker:setText(self.m_titleLabel3, "500023")
	LabelSmoker:setText(self.m_titleLabel, "190371")
end

function RamadanMakePilafDisplayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafDisplayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafDisplayView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RamadanMakePilafDisplayView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function RamadanMakePilafDisplayView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanMakePilafDisplayView_ui

