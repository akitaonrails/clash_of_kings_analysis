----------------------------
-- Author: Elex
-- Date: 2025-10-22 Wednesday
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
local HolyLandArmyDetailCell_ui = class("HolyLandArmyDetailCell_ui")

--#ui propertys


--#function
function HolyLandArmyDetailCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandArmyDetailCell_ui.new()
	CustomUtility:LoadUi("HolyLandArmyDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandArmyDetailCell_ui:initLang()
end

function HolyLandArmyDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandArmyDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandArmyDetailCell_ui

