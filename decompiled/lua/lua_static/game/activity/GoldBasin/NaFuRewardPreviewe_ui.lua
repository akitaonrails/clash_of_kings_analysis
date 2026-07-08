-- @Author: tangwen
-- @Date:   2019-06-06 14:03:05
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-28 16:26:45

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
local NaFuRewardPreviewe_ui = class("NaFuRewardPreviewe_ui")

--#ui propertys


--#function
function NaFuRewardPreviewe_ui:create(owner, viewType, paramTable)
	local ret = NaFuRewardPreviewe_ui.new()
	CustomUtility:LoadUi("NaFuRewardPreviewe.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	-- ret:initTableView()
	return ret
end

function NaFuRewardPreviewe_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NaFuRewardPreviewe_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NaFuRewardPreviewe_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

-- function NaFuRewardPreviewe_ui:initTableView()
-- 	TableViewSmoker:createView(self, "m_contentTable", "game.activity.GoldBasin.NaFuRewardPrevieweCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "NaFuRewardPrevieweCell")
-- end

-- function NaFuRewardPreviewe_ui:setTableViewDataSource(tvName, data)
-- 	TableViewSmoker:refreshTableView(self, tvName, data)
-- end

return NaFuRewardPreviewe_ui

