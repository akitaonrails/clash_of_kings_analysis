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
local RaceSettingBarCell_ui = class("RaceSettingBarCell_ui")

--#ui propertys


--#function
function RaceSettingBarCell_ui:create(owner, viewType, paramTable)
	local ret = RaceSettingBarCell_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingBarCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RaceSettingBarCell_ui:initLang()
end

function RaceSettingBarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingBarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RaceSettingBarCell_ui:onButtonChick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonChick", pSender, event)
end

return RaceSettingBarCell_ui

