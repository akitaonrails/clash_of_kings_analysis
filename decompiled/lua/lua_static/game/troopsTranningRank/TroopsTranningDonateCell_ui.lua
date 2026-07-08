----------------------------
-- Author: Elex
-- Date: 2021-05-17 Monday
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
local TroopsTranningDonateCell_ui = class("TroopsTranningDonateCell_ui")

--#ui propertys


--#function
function TroopsTranningDonateCell_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningDonateCell_ui.new()
	CustomUtility:LoadUi("TroopsTranningDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TroopsTranningDonateCell_ui:initLang()
end

function TroopsTranningDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TroopsTranningDonateCell_ui

