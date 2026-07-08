----------------------------
-- Author: Elex
-- Date: 2019-05-24 Friday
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
local DragonWarmListCell_ui = class("DragonWarmListCell_ui")

--#ui propertys


--#function
function DragonWarmListCell_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmListCell_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWarmListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmListCell_ui:initLang()
end

function DragonWarmListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWarmListCell_ui

