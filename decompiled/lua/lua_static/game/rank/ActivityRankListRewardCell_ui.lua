----------------------------
-- Author: Elex
-- Date: 2017-06-21 Wednesday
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
local ActivityRankListRewardCell_ui = class("ActivityRankListRewardCell_ui")

--#ui propertys


--#function
function ActivityRankListRewardCell_ui:create(owner, viewType)
	local ret = ActivityRankListRewardCell_ui.new()
	CustomUtility:LoadUi("ActivityRankListRewardCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityRankListRewardCell_ui:initLang()
end

function ActivityRankListRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityRankListRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityRankListRewardCell_ui

