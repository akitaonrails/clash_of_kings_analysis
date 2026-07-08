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
local KingdomMilepostFinish_ui = class("KingdomMilepostFinish_ui")

--#ui propertys


--#function
function KingdomMilepostFinish_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostFinish_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostFinish.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostFinish_ui:initLang()
end

function KingdomMilepostFinish_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostFinish_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostFinish_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function KingdomMilepostFinish_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

function KingdomMilepostFinish_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 4, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_subTaskList", "game.KingdomMilepost.finish.KingdomMilepostFinishCell", 1, 5, "KingdomMilepostFinishCell")
end

function KingdomMilepostFinish_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostFinish_ui

