----------------------------
-- Author: Elex
-- Date: 2017-06-22 Thursday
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
local ActivityRankListRankCell_ui = class("ActivityRankListRankCell_ui")

--#ui propertys


--#function
function ActivityRankListRankCell_ui:create(owner, viewType)
	local ret = ActivityRankListRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ActivityRankListRankCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityRankListRankCell_ui:initLang()
end

function ActivityRankListRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityRankListRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityRankListRankCell_ui

