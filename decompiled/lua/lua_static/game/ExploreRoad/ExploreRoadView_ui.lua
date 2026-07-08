----------------------------
-- Author: Elex
-- Date: 2021-04-13 Tuesday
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
local ExploreRoadView_ui = class("ExploreRoadView_ui")

--#ui propertys


--#function
function ExploreRoadView_ui:create(owner, viewType, paramTable)
	local ret = ExploreRoadView_ui.new()
	CustomUtility:LoadUi("ExploreRoadView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ExploreRoadView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "10200711")
	ButtonSmoker:setText(self.m_btnClose, "101274")
end

function ExploreRoadView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExploreRoadView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExploreRoadView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ExploreRoadView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.ExploreRoad.ExploreRoadCell", 1, 10, "ExploreRoadCell")
end

function ExploreRoadView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ExploreRoadView_ui

