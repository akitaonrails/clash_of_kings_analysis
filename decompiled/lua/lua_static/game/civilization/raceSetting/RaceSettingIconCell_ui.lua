----------------------------
-- Author: Elex
-- Date: 2017-06-28 11:36:28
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
local RaceSettingIconCell_ui = class("RaceSettingIconCell_ui")

--#ui propertys


--#function
function RaceSettingIconCell_ui:create(owner, viewType)
	local ret = RaceSettingIconCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("RaceSettingIconCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RaceSettingIconCell_ui:initLang()
end

function RaceSettingIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RaceSettingIconCell_ui

