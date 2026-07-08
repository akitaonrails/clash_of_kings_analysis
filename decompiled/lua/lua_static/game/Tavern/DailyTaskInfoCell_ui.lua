----------------------------
-- Author: Elex
-- Date: 2017-05-15 20:32:37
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
local DailyTaskInfoCell_ui = class("DailyTaskInfoCell_ui")

--#ui propertys


--#function
function DailyTaskInfoCell_ui:create(owner, viewType)
	local ret = DailyTaskInfoCell_ui.new()
	CustomUtility:LoadUi("TaskEverydayInfoViewCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DailyTaskInfoCell_ui:initLang()
end

function DailyTaskInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyTaskInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DailyTaskInfoCell_ui

