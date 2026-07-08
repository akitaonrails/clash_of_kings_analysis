----------------------------
-- Author: Elex
-- Date: 2019-02-15 Friday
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
local FestivalActivitiesRecruitmentNode_ui = class("FestivalActivitiesRecruitmentNode_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesRecruitmentNode_ui:initLang()
	ButtonSmoker:setText(self.m_contectBtn, "4250070")
end

function FestivalActivitiesRecruitmentNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentNode_ui:onClickExchangeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchangeBtn", pSender, event)
end

function FestivalActivitiesRecruitmentNode_ui:onClickContectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContectBtn", pSender, event)
end

function FestivalActivitiesRecruitmentNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRecruitmentTableCell", 1, 10, "FestivalActivitiesRecruitmentTableCell")
end

function FestivalActivitiesRecruitmentNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesRecruitmentNode_ui

