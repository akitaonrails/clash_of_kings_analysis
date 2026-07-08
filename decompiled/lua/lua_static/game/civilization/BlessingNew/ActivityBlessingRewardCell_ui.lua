----------------------------
-- Author: Elex
-- Date: 2024-12-10 Tuesday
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
local ActivityBlessingRewardCell_ui = class("ActivityBlessingRewardCell_ui")

--#ui propertys


--#function
function ActivityBlessingRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityBlessingRewardCell_ui.new()
	CustomUtility:LoadUi("ActivityBlessingRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityBlessingRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function ActivityBlessingRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityBlessingRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityBlessingRewardCell_ui

