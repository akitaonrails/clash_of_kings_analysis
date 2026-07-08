----------------------------
-- Author: Elex
-- Date: 2025-03-05 Wednesday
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
local ActivityMapleStoryBookView_ui = class("ActivityMapleStoryBookView_ui")

--#ui propertys


--#function
function ActivityMapleStoryBookView_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryBookView_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryBookView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryBookView_ui:initLang()
end

function ActivityMapleStoryBookView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryBookView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryBookView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

return ActivityMapleStoryBookView_ui

