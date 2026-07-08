----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local RaceSettingCell_ui = class("RaceSettingCell_ui")

--#ui propertys


--#function
function RaceSettingCell_ui:create(owner, viewType, paramTable)
	local ret = RaceSettingCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RaceSettingCell_ui:initLang()
end

function RaceSettingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RaceSettingCell_ui

