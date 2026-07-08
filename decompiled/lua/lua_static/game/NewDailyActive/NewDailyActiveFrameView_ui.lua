----------------------------
-- Author: Elex
-- Date: 2018-05-31 Thursday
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
local NewDailyActiveFrameView_ui = class("NewDailyActiveFrameView_ui")

--#ui propertys


--#function
function NewDailyActiveFrameView_ui:create(owner, viewType, paramTable)
	local ret = NewDailyActiveFrameView_ui.new()
	CustomUtility:LoadUi("NewDailyActiveFrameView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewDailyActiveFrameView_ui:initLang()
end

function NewDailyActiveFrameView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewDailyActiveFrameView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewDailyActiveFrameView_ui:onQuestButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuestButtonClick", pSender, event)
end

function NewDailyActiveFrameView_ui:onDailyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDailyButtonClick", pSender, event)
end

return NewDailyActiveFrameView_ui

