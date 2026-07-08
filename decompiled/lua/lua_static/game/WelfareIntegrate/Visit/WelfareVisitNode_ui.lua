----------------------------
-- Author: Elex
-- Date: 2022-07-28 Thursday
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
local WelfareVisitNode_ui = class("WelfareVisitNode_ui")

--#ui propertys


--#function
function WelfareVisitNode_ui:create(owner, viewType, paramTable)
	local ret = WelfareVisitNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareVisitNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WelfareVisitNode_ui:initLang()
end

function WelfareVisitNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareVisitNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareVisitNode_ui:onClickTipsBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipsBtn", pSender, event)
end

function WelfareVisitNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function WelfareVisitNode_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

function WelfareVisitNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function WelfareVisitNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WelfareVisitNode_ui

