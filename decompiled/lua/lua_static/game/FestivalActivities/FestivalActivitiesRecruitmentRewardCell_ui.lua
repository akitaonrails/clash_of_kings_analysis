----------------------------
-- Author: Elex
-- Date: 2019-01-24 Thursday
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
local FestivalActivitiesRecruitmentRewardCell_ui = class("FestivalActivitiesRecruitmentRewardCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRecruitmentRewardCell_ui:initLang()
end

function FestivalActivitiesRecruitmentRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentRewardCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function FestivalActivitiesRecruitmentRewardCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function FestivalActivitiesRecruitmentRewardCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

function FestivalActivitiesRecruitmentRewardCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function FestivalActivitiesRecruitmentRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesRecruitmentRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRecruitmentRewardCell_ui

