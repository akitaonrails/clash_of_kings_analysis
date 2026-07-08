----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local FestivalActivitiesDragonGoldNode_ui = class("FestivalActivitiesDragonGoldNode_ui")

--#ui propertys


--#function
function FestivalActivitiesDragonGoldNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDragonGoldNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDragonGoldNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesDragonGoldNode_ui:initLang()
end

function FestivalActivitiesDragonGoldNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDragonGoldNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDragonGoldNode_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_activity", "game.FestivalActivities.FestivalActivitiesDragonGoldCell", 1, 3, "FestivalActivitiesDragonGoldCell")
end

function FestivalActivitiesDragonGoldNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesDragonGoldNode_ui

