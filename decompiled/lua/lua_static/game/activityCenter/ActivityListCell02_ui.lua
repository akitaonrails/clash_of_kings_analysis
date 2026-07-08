----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local ActivityListCell02_ui = class("ActivityListCell02_ui")

--#ui propertys


--#function
function ActivityListCell02_ui:create(owner, viewType, paramTable)
	local ret = ActivityListCell02_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:LoadUi("ActivityListCell02.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityListCell02_ui:initLang()
end

function ActivityListCell02_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityListCell02_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityListCell02_ui

