----------------------------
-- Author: Elex
-- Date: 2020-03-05 Thursday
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
local ActivityNpcListCell_ui = class("ActivityNpcListCell_ui")

--#ui propertys


--#function
function ActivityNpcListCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityNpcListCell_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:LoadUi("ActivityNpcListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityNpcListCell_ui:initLang()
end

function ActivityNpcListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityNpcListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityNpcListCell_ui

