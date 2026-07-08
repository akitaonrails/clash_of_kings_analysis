----------------------------
-- Author: Elex
-- Date: 2022-08-04 Thursday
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
local ActivityListCell04_ui = class("ActivityListCell04_ui")

--#ui propertys


--#function
function ActivityListCell04_ui:create(owner, viewType, paramTable)
	local ret = ActivityListCell04_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActivityListCell04.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityListCell04_ui:initLang()
end

function ActivityListCell04_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityListCell04_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityListCell04_ui

