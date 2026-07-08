----------------------------
-- Author: Elex
-- Date: 2019-01-28 Monday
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
local FestivalActivitiesRecruitmentRewardView_ui = class("FestivalActivitiesRecruitmentRewardView_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentRewardView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentRewardView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRecruitmentRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "4250071")
	ButtonSmoker:setText(self.m_contectBtn, "4250070")
	ButtonSmoker:setText(self.m_useBtn, "105460")
end

function FestivalActivitiesRecruitmentRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentRewardView_ui:onClickContectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContectBtn", pSender, event)
end

function FestivalActivitiesRecruitmentRewardView_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function FestivalActivitiesRecruitmentRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRecruitmentRewardCell", 1, 4, "FestivalActivitiesRecruitmentRewardCell")
end

function FestivalActivitiesRecruitmentRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRecruitmentRewardView_ui

