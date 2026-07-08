----------------------------
-- Author: Elex
-- Date: 2019-07-19 Friday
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
local DragonTowerSweepResultCell_ui = class("DragonTowerSweepResultCell_ui")

--#ui propertys


--#function
function DragonTowerSweepResultCell_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerSweepResultCell_ui.new()
	CustomUtility:LoadUi("DragonTowerSweepResultCell_lua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTowerSweepResultCell_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "169011")
end

function DragonTowerSweepResultCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerSweepResultCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonTowerSweepResultCell_ui

