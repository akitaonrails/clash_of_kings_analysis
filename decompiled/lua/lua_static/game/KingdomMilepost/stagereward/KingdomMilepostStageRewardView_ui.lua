----------------------------
-- Author: Elex
-- Date: 2022-08-02 Tuesday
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
local KingdomMilepostStageRewardView_ui = class("KingdomMilepostStageRewardView_ui")

--#ui propertys


--#function
function KingdomMilepostStageRewardView_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostStageRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostStageRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostStageRewardView_ui:initLang()
	LabelSmoker:setText(self.m_title, "683915")
end

function KingdomMilepostStageRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostStageRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostStageRewardView_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function KingdomMilepostStageRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 0, "FestivalActivitiesRewardCell")
end

function KingdomMilepostStageRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostStageRewardView_ui

