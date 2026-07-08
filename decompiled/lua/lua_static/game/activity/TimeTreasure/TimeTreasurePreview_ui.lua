-- @Author: tangwen
-- @Date:   2019-06-06 14:03:05
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:58:38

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
local TimeTreasurePreview_ui = class("TimeTreasurePreview_ui")

--#ui propertys


--#function
function TimeTreasurePreview_ui:create(owner, viewType, paramTable)
	local ret = TimeTreasurePreview_ui.new()
	CustomUtility:LoadUi("RacingRankRewardPreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function TimeTreasurePreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TimeTreasurePreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TimeTreasurePreview_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function TimeTreasurePreview_ui:initTableView()
	
	TableViewSmoker:createView(self, "m_contentTable", "game.activity.TimeTreasure.TimeTreasurePreviewCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "TimeTreasurePreviewCell")
end

function TimeTreasurePreview_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TimeTreasurePreview_ui

