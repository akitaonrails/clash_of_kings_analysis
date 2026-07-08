----------------------------
-- Author: Elex
-- Date: 2019-02-13 Wednesday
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
local FestivalActivitiesQuestionNode_v2_ui = class("FestivalActivitiesQuestionNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesQuestionNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesQuestionNode_v2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesQuestionNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesQuestionNode_v2_ui:initLang()
end

function FestivalActivitiesQuestionNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesQuestionNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesQuestionNode_v2_ui:onClickAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAnswer", pSender, event)
end

function FestivalActivitiesQuestionNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 3, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesQuestionNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesQuestionNode_v2_ui

