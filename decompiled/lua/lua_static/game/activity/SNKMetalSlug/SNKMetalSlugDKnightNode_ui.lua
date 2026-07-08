----------------------------
-- Author: Elex
-- Date: 2018-11-02 Friday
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
local SNKMetalSlugDKnightNode_ui = class("SNKMetalSlugDKnightNode_ui")

--#ui propertys


--#function
function SNKMetalSlugDKnightNode_ui:create(owner, viewType, paramTable)
	local ret = SNKMetalSlugDKnightNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SNKMetalSlugDKnightNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SNKMetalSlugDKnightNode_ui:initLang()
end

function SNKMetalSlugDKnightNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKMetalSlugDKnightNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SNKMetalSlugDKnightNode_ui:onClickAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAnswer", pSender, event)
end

function SNKMetalSlugDKnightNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function SNKMetalSlugDKnightNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SNKMetalSlugDKnightNode_ui

