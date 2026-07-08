----------------------------
-- Author: Elex
-- Date: 2022-05-26 Thursday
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
local ActivityPageCell_ui = class("ActivityPageCell_ui")

--#ui propertys


--#function
function ActivityPageCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityPageCell_ui.new()
	CustomUtility:LoadUi("ActivityPageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityPageCell_ui:initLang()
end

function ActivityPageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityPageCell_ui

