----------------------------
-- Author: Elex
-- Date: 2018-09-04 Tuesday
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
local AncestralTrialLoading_ui = class("AncestralTrialLoading_ui")

--#ui propertys


--#function
function AncestralTrialLoading_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialLoading_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldAncestralLoading.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialLoading_ui:initLang()
end

function AncestralTrialLoading_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialLoading_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialLoading_ui

