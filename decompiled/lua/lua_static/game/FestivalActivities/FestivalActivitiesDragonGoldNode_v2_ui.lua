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
local FestivalActivitiesDragonGoldNode_v2_ui = class("FestivalActivitiesDragonGoldNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesDragonGoldNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDragonGoldNode_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDragonGoldNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesDragonGoldNode_v2_ui:initLang()
end

function FestivalActivitiesDragonGoldNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDragonGoldNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDragonGoldNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_activity", "game.FestivalActivities.FestivalActivitiesDragonGoldCell_v2", 1, 5, "FestivalActivitiesDragonGoldCell_v2")
end

function FestivalActivitiesDragonGoldNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesDragonGoldNode_v2_ui

