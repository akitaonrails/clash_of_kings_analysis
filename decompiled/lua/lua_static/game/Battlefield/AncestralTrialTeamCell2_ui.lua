----------------------------
-- Author: Elex
-- Date: 2021-01-05 Tuesday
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
local AncestralTrialTeamCell2_ui = class("AncestralTrialTeamCell2_ui")

--#ui propertys


--#function
function AncestralTrialTeamCell2_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialTeamCell2_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("BattlefieldAncestralTeamCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialTeamCell2_ui:initLang()
end

function AncestralTrialTeamCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialTeamCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialTeamCell2_ui

