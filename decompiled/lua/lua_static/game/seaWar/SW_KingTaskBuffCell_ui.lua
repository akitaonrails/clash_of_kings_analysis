----------------------------
-- Author: Elex
-- Date: 2022-04-06 Wednesday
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
local SW_KingTaskBuffCell_ui = class("SW_KingTaskBuffCell_ui")

--#ui propertys


--#function
function SW_KingTaskBuffCell_ui:create(owner, viewType, paramTable)
	local ret = SW_KingTaskBuffCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SW_KingTaskBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_KingTaskBuffCell_ui:initLang()
end

function SW_KingTaskBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_KingTaskBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SW_KingTaskBuffCell_ui

