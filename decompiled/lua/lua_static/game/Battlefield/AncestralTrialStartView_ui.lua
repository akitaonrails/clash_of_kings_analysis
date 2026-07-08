----------------------------
-- Author: Elex
-- Date: 2018-07-31 Tuesday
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
local AncestralTrialStartView_ui = class("AncestralTrialStartView_ui")

--#ui propertys


--#function
function AncestralTrialStartView_ui:create(owner, viewType)
	local ret = AncestralTrialStartView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldAncestralStart.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialStartView_ui:initLang()
end

function AncestralTrialStartView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialStartView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialStartView_ui

