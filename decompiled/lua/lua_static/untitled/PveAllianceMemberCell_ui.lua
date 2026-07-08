----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local PveAllianceMemberCell_ui = class("PveAllianceMemberCell_ui")

--#ui propertys


--#function
function PveAllianceMemberCell_ui:create(owner, viewType, paramTable)
	local ret = PveAllianceMemberCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveAllianceMemberCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveAllianceMemberCell_ui:initLang()
end

function PveAllianceMemberCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveAllianceMemberCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveAllianceMemberCell_ui

