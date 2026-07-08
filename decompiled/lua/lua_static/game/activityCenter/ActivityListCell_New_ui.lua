----------------------------
-- Author: Elex
-- Date: 2018-07-18 Wednesday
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
local ActivityListCell_New_ui = class("ActivityListCell_New_ui")

--#ui propertys


--#function
function ActivityListCell_New_ui:create(owner, viewType, paramTable)
	local ret = ActivityListCell_New_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:LoadUi("ActivityListCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityListCell_New_ui:initLang()
end

function ActivityListCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityListCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityListCell_New_ui

