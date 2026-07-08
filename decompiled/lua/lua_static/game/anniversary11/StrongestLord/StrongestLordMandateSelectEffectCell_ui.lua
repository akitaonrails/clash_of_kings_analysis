----------------------------
-- Author: Elex
-- Date: 2025-07-24 Thursday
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
local StrongestLordMandateSelectEffectCell_ui = class("StrongestLordMandateSelectEffectCell_ui")

--#ui propertys


--#function
function StrongestLordMandateSelectEffectCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordMandateSelectEffectCell_ui.new()
	CustomUtility:LoadUi("StrongestLordMandateSelectEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordMandateSelectEffectCell_ui:initLang()
end

function StrongestLordMandateSelectEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordMandateSelectEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StrongestLordMandateSelectEffectCell_ui

