----------------------------
-- Author: Elex
-- Date: 2020-07-22 Wednesday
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
local WatchTowerSettingCasleLvCell_ui = class("WatchTowerSettingCasleLvCell_ui")

--#ui propertys


--#function
function WatchTowerSettingCasleLvCell_ui:create(owner, viewType, paramTable)
	local ret = WatchTowerSettingCasleLvCell_ui.new()
	CustomUtility:LoadUi("WatchTowerSettingCasleLvCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WatchTowerSettingCasleLvCell_ui:initLang()
end

function WatchTowerSettingCasleLvCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WatchTowerSettingCasleLvCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WatchTowerSettingCasleLvCell_ui

