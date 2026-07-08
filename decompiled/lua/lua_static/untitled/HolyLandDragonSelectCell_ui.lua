----------------------------
-- Author: Elex
-- Date: 2025-01-20 Monday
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
local HolyLandDragonSelectCell_ui = class("HolyLandDragonSelectCell_ui")

--#ui propertys


--#function
function HolyLandDragonSelectCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandDragonSelectCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("HolyLandDragonSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandDragonSelectCell_ui:initLang()
end

function HolyLandDragonSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandDragonSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandDragonSelectCell_ui

