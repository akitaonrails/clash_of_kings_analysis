----------------------------
-- Author: Elex
-- Date: 2022-06-15 Wednesday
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
local SevenDayTaskRewardIconCell_ui = class("SevenDayTaskRewardIconCell_ui")

--#ui propertys


--#function
function SevenDayTaskRewardIconCell_ui:create(owner, viewType, paramTable)
	local ret = SevenDayTaskRewardIconCell_ui.new()
	CustomUtility:LoadUi("SevenDayTaskRewardIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDayTaskRewardIconCell_ui:initLang()
end

function SevenDayTaskRewardIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayTaskRewardIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SevenDayTaskRewardIconCell_ui

