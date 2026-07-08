----------------------------
-- Author: Elex
-- Date: 2019-04-28 Sunday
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
local KingReturnMissionView_new_ui = class("KingReturnMissionView_new_ui")

--#ui propertys


--#function
function KingReturnMissionView_new_ui:create(owner, viewType, paramTable)
	local ret = KingReturnMissionView_new_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(521, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingReturnMissionView_new.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnMissionView_new_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton31, "102137")
end

function KingReturnMissionView_new_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnMissionView_new_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnMissionView_new_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function KingReturnMissionView_new_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function KingReturnMissionView_new_ui:onChestBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChestBtnClick", pSender, event)
end

function KingReturnMissionView_new_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnMissionCell", 1, 5, "KingReturnMissionCell")
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function KingReturnMissionView_new_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnMissionView_new_ui

