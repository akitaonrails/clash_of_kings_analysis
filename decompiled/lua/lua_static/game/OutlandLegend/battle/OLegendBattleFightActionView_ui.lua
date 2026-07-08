----------------------------
-- Author: Elex
-- Date: 2025-02-20 Thursday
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
local OLegendBattleFightActionView_ui = class("OLegendBattleFightActionView_ui")

--#ui propertys


--#function
function OLegendBattleFightActionView_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleFightActionView_ui.new()
	CustomUtility:LoadUi("OLegendBattleFightActionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleFightActionView_ui:initLang()
end

function OLegendBattleFightActionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleFightActionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendBattleFightActionView_ui

