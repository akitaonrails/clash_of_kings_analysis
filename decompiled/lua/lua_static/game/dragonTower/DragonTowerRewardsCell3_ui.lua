----------------------------
-- Author: Elex
-- Date: 2022-10-11 Tuesday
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
local DragonTowerRewardsCell3_ui = class("DragonTowerRewardsCell3_ui")

--#ui propertys


--#function
function DragonTowerRewardsCell3_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerRewardsCell3_ui.new()
	CustomUtility:LoadUi("DragonTowerRewardsCell3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTowerRewardsCell3_ui:initLang()
end

function DragonTowerRewardsCell3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerRewardsCell3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonTowerRewardsCell3_ui

