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
local BasinRateView_ui = class("BasinRateView_ui")

--#ui propertys


--#function
function BasinRateView_ui:create(owner, viewType, paramTable)
	local ret = BasinRateView_ui.new()
	CustomUtility:LoadUi("BasinRateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function BasinRateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BasinRateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BasinRateView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function BasinRateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.activity.GoldBasin.BasinRateViewCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "BasinRateViewCell")
	TableViewSmoker:createView(self, "m_contentTable1", "game.activity.GoldBasin.BasinRateViewCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "BasinRateViewCell")
end

function BasinRateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BasinRateView_ui

