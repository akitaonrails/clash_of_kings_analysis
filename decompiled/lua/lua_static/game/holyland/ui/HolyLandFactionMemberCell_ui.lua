----------------------------
-- Author: Elex
-- Date: 2025-08-12 Tuesday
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
local HolyLandFactionMemberCell_ui = class("HolyLandFactionMemberCell_ui")

--#ui propertys


--#function
function HolyLandFactionMemberCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFactionMemberCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandFactionMemberCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFactionMemberCell_ui:initLang()
end

function HolyLandFactionMemberCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFactionMemberCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandFactionMemberCell_ui

