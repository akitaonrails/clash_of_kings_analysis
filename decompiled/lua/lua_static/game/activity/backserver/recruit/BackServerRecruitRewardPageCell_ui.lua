----------------------------
-- Author: Elex
-- Date: 2023-05-25 Thursday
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
local BackServerRecruitRewardPageCell_ui = class("BackServerRecruitRewardPageCell_ui")

--#ui propertys


--#function
function BackServerRecruitRewardPageCell_ui:create(owner, viewType, paramTable)
	local ret = BackServerRecruitRewardPageCell_ui.new()
	CustomUtility:LoadUi("BackServerRecruitRewardPageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerRecruitRewardPageCell_ui:initLang()
end

function BackServerRecruitRewardPageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerRecruitRewardPageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerRecruitRewardPageCell_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function BackServerRecruitRewardPageCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function BackServerRecruitRewardPageCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerRecruitRewardPageCell_ui

