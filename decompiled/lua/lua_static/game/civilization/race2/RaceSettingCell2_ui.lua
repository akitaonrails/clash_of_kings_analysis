----------------------------
-- Author: Elex
-- Date: 2022-02-17 Thursday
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
local RaceSettingCell2_ui = class("RaceSettingCell2_ui")

--#ui propertys


--#function
function RaceSettingCell2_ui:create(owner, viewType, paramTable)
	local ret = RaceSettingCell2_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RaceSettingCell2_ui:initLang()
end

function RaceSettingCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RaceSettingCell2_ui

