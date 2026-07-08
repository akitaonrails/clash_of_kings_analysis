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
local BackServerBeRecruitRewardCell_ui = class("BackServerBeRecruitRewardCell_ui")

--#ui propertys


--#function
function BackServerBeRecruitRewardCell_ui:create(owner, viewType, paramTable)
	local ret = BackServerBeRecruitRewardCell_ui.new()
	CustomUtility:LoadUi("BackServerBeRecruitRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerBeRecruitRewardCell_ui:initLang()
end

function BackServerBeRecruitRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerBeRecruitRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerBeRecruitRewardCell_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function BackServerBeRecruitRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function BackServerBeRecruitRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerBeRecruitRewardCell_ui

