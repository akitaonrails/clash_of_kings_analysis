----------------------------
-- Author: Elex
-- Date: 2018-01-25 Thursday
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
local ActivityWeekCell_ui = class("ActivityWeekCell_ui")

--#ui propertys


--#function
function ActivityWeekCell_ui:create(owner, viewType)
	local ret = ActivityWeekCell_ui.new()
	CustomUtility:LoadUi("ActivityWeekCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityWeekCell_ui:initLang()
end

function ActivityWeekCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityWeekCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityWeekCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return ActivityWeekCell_ui

