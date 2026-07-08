----------------------------
-- Author: Elex
-- Date: 2025-04-17 Thursday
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
local ActivityMapleStoryJingTongView_ui = class("ActivityMapleStoryJingTongView_ui")

--#ui propertys


--#function
function ActivityMapleStoryJingTongView_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryJingTongView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryJingTongView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryJingTongView_ui:initLang()
end

function ActivityMapleStoryJingTongView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryJingTongView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryJingTongView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function ActivityMapleStoryJingTongView_ui:onBtnTipsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTipsClick", pSender, event)
end

return ActivityMapleStoryJingTongView_ui

