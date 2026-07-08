----------------------------
-- Author: Elex
-- Date: 2020-08-25 Tuesday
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
local GeocentricTreasureTaskView_ui = class("GeocentricTreasureTaskView_ui")

--#ui propertys


--#function
function GeocentricTreasureTaskView_ui:create(owner, viewType, paramTable)
	local ret = GeocentricTreasureTaskView_ui.new()
	CustomUtility:LoadUi("GeocentricTreasureTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GeocentricTreasureTaskView_ui:initLang()
end

function GeocentricTreasureTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GeocentricTreasureTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GeocentricTreasureTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.GeocentricTreasure.GeocentricTreasureTaskCell", 1, 10, "GoldDigTreasureTaskCell")
end

function GeocentricTreasureTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GeocentricTreasureTaskView_ui

