----------------------------
-- Author: Elex
-- Date: 2025-10-16 Thursday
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
local HolyLandArmyDetailCell1_ui = class("HolyLandArmyDetailCell1_ui")

--#ui propertys


--#function
function HolyLandArmyDetailCell1_ui:create(owner, viewType, paramTable)
	local ret = HolyLandArmyDetailCell1_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandArmyDetailCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandArmyDetailCell1_ui:initLang()
end

function HolyLandArmyDetailCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandArmyDetailCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandArmyDetailCell1_ui

