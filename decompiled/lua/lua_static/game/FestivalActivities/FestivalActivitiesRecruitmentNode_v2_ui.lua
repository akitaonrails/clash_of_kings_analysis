----------------------------
-- Author: Elex
-- Date: 2019-03-18 Monday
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
local FestivalActivitiesRecruitmentNode_v2_ui = class("FestivalActivitiesRecruitmentNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentNode_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRecruitmentNode_v2_ui:initLang()
	ButtonSmoker:setText(self.m_contectBtn, "4250070")
end

function FestivalActivitiesRecruitmentNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentNode_v2_ui:onClickExchangeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchangeBtn", pSender, event)
end

function FestivalActivitiesRecruitmentNode_v2_ui:onClickContectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContectBtn", pSender, event)
end

function FestivalActivitiesRecruitmentNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRecruitmentTableCell", 1, 10, "FestivalActivitiesRecruitmentTableCell")
end

function FestivalActivitiesRecruitmentNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRecruitmentNode_v2_ui

