----------------------------
-- Author: Elex
-- Date: 2025-09-25 Thursday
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
local HolyLandMileStone_ui = class("HolyLandMileStone_ui")

--#ui propertys


--#function
function HolyLandMileStone_ui:create(owner, viewType, paramTable)
	local ret = HolyLandMileStone_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandMileStone.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandMileStone_ui:initLang()
end

function HolyLandMileStone_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandMileStone_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandMileStone_ui

