----------------------------
-- Author: Elex
-- Date: 2017-08-22 16:59:32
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
local ActivityThreeYearPopupView_ui = class("ActivityThreeYearPopupView_ui")

--#ui propertys


--#function
function ActivityThreeYearPopupView_ui:create(owner, viewType)
	local ret = ActivityThreeYearPopupView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ActivityThreeYearPopupView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityThreeYearPopupView_ui:initLang()
end

function ActivityThreeYearPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityThreeYearPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityThreeYearPopupView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function ActivityThreeYearPopupView_ui:onRefreshButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshButtonClick", pSender, event)
end

function ActivityThreeYearPopupView_ui:onRandomButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRandomButtonClick", pSender, event)
end

function ActivityThreeYearPopupView_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return ActivityThreeYearPopupView_ui

