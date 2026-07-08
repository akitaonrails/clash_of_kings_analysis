----------------------------
-- Author: Elex
-- Date: 2020-12-08 Tuesday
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
local WatchTowerSettingCell_ui = class("WatchTowerSettingCell_ui")

--#ui propertys


--#function
function WatchTowerSettingCell_ui:create(owner, viewType, paramTable)
	local ret = WatchTowerSettingCell_ui.new()
	CustomUtility:LoadUi("WatchTowerSettingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WatchTowerSettingCell_ui:initLang()
end

function WatchTowerSettingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WatchTowerSettingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WatchTowerSettingCell_ui

