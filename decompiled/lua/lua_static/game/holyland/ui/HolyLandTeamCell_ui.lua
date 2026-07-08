----------------------------
-- Author: Elex
-- Date: 2025-08-05 Tuesday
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
local HolyLandTeamCell_ui = class("HolyLandTeamCell_ui")

--#ui propertys


--#function
function HolyLandTeamCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandTeamCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HolyLandTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandTeamCell_ui:initLang()
end

function HolyLandTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandTeamCell_ui

