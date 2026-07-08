----------------------------
-- Author: Elex
-- Date: 2017-08-21 13:46:48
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
local ActivityThreeYearPopupCell_ui = class("ActivityThreeYearPopupCell_ui")

--#ui propertys


--#function
function ActivityThreeYearPopupCell_ui:create(owner, viewType)
	local ret = ActivityThreeYearPopupCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("ActivityThreeYearPopupCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityThreeYearPopupCell_ui:initLang()
end

function ActivityThreeYearPopupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityThreeYearPopupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityThreeYearPopupCell_ui

