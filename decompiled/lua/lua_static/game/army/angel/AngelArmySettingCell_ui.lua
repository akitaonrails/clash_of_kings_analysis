----------------------------
-- Author: Elex
-- Date: 2020-08-27 Thursday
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
local AngelArmySettingCell_ui = class("AngelArmySettingCell_ui")

--#ui propertys


--#function
function AngelArmySettingCell_ui:create(owner, viewType, paramTable)
	local ret = AngelArmySettingCell_ui.new()
	CustomUtility:LoadUi("AngelArmySettingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AngelArmySettingCell_ui:initLang()
end

function AngelArmySettingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AngelArmySettingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AngelArmySettingCell_ui

