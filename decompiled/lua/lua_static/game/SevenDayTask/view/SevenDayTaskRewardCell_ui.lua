----------------------------
-- Author: Elex
-- Date: 2022-06-10 Friday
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
local SevenDayTaskRewardCell_ui = class("SevenDayTaskRewardCell_ui")

--#ui propertys


--#function
function SevenDayTaskRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SevenDayTaskRewardCell_ui.new()
	CustomUtility:LoadUi("SevenDayTaskRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDayTaskRewardCell_ui:initLang()
end

function SevenDayTaskRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayTaskRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SevenDayTaskRewardCell_ui

