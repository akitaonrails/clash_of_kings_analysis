----------------------------
-- Author: Elex
-- Date: 2021-06-28 Monday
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
local EastRoadCommonDonateCell_ui = class("EastRoadCommonDonateCell_ui")

--#ui propertys


--#function
function EastRoadCommonDonateCell_ui:create(owner, viewType, paramTable)
	local ret = EastRoadCommonDonateCell_ui.new()
	CustomUtility:LoadUi("EastRoadCommonDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EastRoadCommonDonateCell_ui:initLang()
end

function EastRoadCommonDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadCommonDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EastRoadCommonDonateCell_ui

