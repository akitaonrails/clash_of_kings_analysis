----------------------------
-- Author: Elex
-- Date: 2017-05-15 20:32:24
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
local DailyTaskCell_ui = class("DailyTaskCell_ui")

--#ui propertys


--#function
function DailyTaskCell_ui:create(owner, viewType)
	local ret = DailyTaskCell_ui.new()
	CustomUtility:LoadUi("TaskEverydayViewCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DailyTaskCell_ui:initLang()
end

function DailyTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DailyTaskCell_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

function DailyTaskCell_ui:onAward_01ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAward_01ButtonClick", pSender, event)
end

function DailyTaskCell_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

return DailyTaskCell_ui

