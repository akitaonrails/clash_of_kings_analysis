----------------------------
-- Author: Elex
-- Date: 2025-02-18 Tuesday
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
local HolyLandCityCell_ui = class("HolyLandCityCell_ui")

--#ui propertys


--#function
function HolyLandCityCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandCityCell_ui.new()
	CustomUtility:LoadUi("HolyLandCityCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandCityCell_ui:initLang()
end

function HolyLandCityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandCityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandCityCell_ui:onOpenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenClick", pSender, event)
end

return HolyLandCityCell_ui

