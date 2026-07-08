----------------------------
-- Author: Elex
-- Date: 2018-08-09 Thursday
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
local AncestralTrialScoreCell_ui = class("AncestralTrialScoreCell_ui")

--#ui propertys


--#function
function AncestralTrialScoreCell_ui:create(owner, viewType)
	local ret = AncestralTrialScoreCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralScoreCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialScoreCell_ui:initLang()
end

function AncestralTrialScoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialScoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialScoreCell_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

return AncestralTrialScoreCell_ui

