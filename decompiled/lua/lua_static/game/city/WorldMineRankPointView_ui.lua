----------------------------
-- Author: Elex
-- Date: 2017-06-05 01:56:31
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
local WorldMineRankPointView_ui = class("WorldMineRankPointView_ui")

--#ui propertys


--#function
function WorldMineRankPointView_ui:create(owner, viewType)
	local ret = WorldMineRankPointView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("WorldMineRankPointView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function WorldMineRankPointView_ui:initLang()
end

function WorldMineRankPointView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldMineRankPointView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldMineRankPointView_ui:initTableView()
	TableViewSmoker:createView(self, "m_stepList", "game.city.WorldMineRankPointCell", 0, 10, "WorldMineRankPointCell")
end

function WorldMineRankPointView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WorldMineRankPointView_ui

