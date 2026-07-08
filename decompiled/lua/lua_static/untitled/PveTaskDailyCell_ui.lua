----------------------------
-- Author: Elex
-- Date: 2023-12-08 Friday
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
local PveTaskDailyCell_ui = class("PveTaskDailyCell_ui")

--#ui propertys


--#function
function PveTaskDailyCell_ui:create(owner, viewType, paramTable)
	local ret = PveTaskDailyCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("PveTaskDailyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskDailyCell_ui:initLang()
end

function PveTaskDailyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskDailyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskDailyCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return PveTaskDailyCell_ui

