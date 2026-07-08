----------------------------
-- Author: Elex
-- Date: 2021-01-07 Thursday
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
local AllianceFlagDonateCell_ui = class("AllianceFlagDonateCell_ui")

--#ui propertys


--#function
function AllianceFlagDonateCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceFlagDonateCell_ui.new()
	CustomUtility:LoadUi("AllianceFlagDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceFlagDonateCell_ui:initLang()
end

function AllianceFlagDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceFlagDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceFlagDonateCell_ui

