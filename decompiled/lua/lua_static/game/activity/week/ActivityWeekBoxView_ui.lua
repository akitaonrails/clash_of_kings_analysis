----------------------------
-- Author: Elex
-- Date: 2018-01-24 Wednesday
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
local ActivityWeekBoxView_ui = class("ActivityWeekBoxView_ui")

--#ui propertys


--#function
function ActivityWeekBoxView_ui:create(owner, viewType)
	local ret = ActivityWeekBoxView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ActivityWeekBoxView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityWeekBoxView_ui:initLang()
end

function ActivityWeekBoxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityWeekBoxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityWeekBoxView_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

return ActivityWeekBoxView_ui

