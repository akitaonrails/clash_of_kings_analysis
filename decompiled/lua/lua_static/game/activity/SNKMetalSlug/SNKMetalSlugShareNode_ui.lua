----------------------------
-- Author: Elex
-- Date: 2018-10-30 Tuesday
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
local SNKMetalSlugShareNode_ui = class("SNKMetalSlugShareNode_ui")

--#ui propertys


--#function
function SNKMetalSlugShareNode_ui:create(owner, viewType, paramTable)
	local ret = SNKMetalSlugShareNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SNKMetalSlugShareNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SNKMetalSlugShareNode_ui:initLang()
end

function SNKMetalSlugShareNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKMetalSlugShareNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SNKMetalSlugShareNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function SNKMetalSlugShareNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function SNKMetalSlugShareNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SNKMetalSlugShareNode_ui

