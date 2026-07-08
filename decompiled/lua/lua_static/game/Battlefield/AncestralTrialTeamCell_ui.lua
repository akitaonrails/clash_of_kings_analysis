----------------------------
-- Author: Elex
-- Date: 2021-03-22 Monday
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
local AncestralTrialTeamCell_ui = class("AncestralTrialTeamCell_ui")

--#ui propertys


--#function
function AncestralTrialTeamCell_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialTeamCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialTeamCell_ui:initLang()
end

function AncestralTrialTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialTeamCell_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

return AncestralTrialTeamCell_ui

