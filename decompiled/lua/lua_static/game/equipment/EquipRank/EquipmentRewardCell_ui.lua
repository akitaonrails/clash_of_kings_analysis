----------------------------
-- Author: Elex
-- Date: 2019-01-23 Wednesday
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
local EquipmentRewardCell_ui = class("EquipmentRewardCell_ui")

--#ui propertys


--#function
function EquipmentRewardCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRewardCell_ui.new()
	CustomUtility:LoadUi("EquipmentRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentRewardCell_ui:initLang()
end

function EquipmentRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentRewardCell_ui

