----------------------------
-- Author: Elex
-- Date: 2018-11-05 Monday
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
local SNKMetalSlugVisitNode_ui = class("SNKMetalSlugVisitNode_ui")

--#ui propertys


--#function
function SNKMetalSlugVisitNode_ui:create(owner, viewType, paramTable)
	local ret = SNKMetalSlugVisitNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SNKMetalSlugVisitNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SNKMetalSlugVisitNode_ui:initLang()
end

function SNKMetalSlugVisitNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKMetalSlugVisitNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SNKMetalSlugVisitNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function SNKMetalSlugVisitNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function SNKMetalSlugVisitNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SNKMetalSlugVisitNode_ui

