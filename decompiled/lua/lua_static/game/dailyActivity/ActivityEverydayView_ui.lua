----------------------------
-- Author: Elex
-- Date: 2017-11-08 Wednesday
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
local ActivityEverydayView_ui = class("ActivityEverydayView_ui")

--#ui propertys


--#function
function ActivityEverydayView_ui:create(owner, viewType)
	local ret = ActivityEverydayView_ui.new()
	CustomUtility:LoadUi("ActivityEverydayView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityEverydayView_ui:initLang()
end

function ActivityEverydayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityEverydayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityEverydayView_ui

