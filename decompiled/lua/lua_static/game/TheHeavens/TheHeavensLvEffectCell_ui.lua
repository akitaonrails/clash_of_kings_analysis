----------------------------
-- Author: Elex
-- Date: 2024-04-23 Tuesday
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
local TheHeavensLvEffectCell_ui = class("TheHeavensLvEffectCell_ui")

--#ui propertys


--#function
function TheHeavensLvEffectCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensLvEffectCell_ui.new()
	CustomUtility:DoRes(308, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensLvEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensLvEffectCell_ui:initLang()
end

function TheHeavensLvEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensLvEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensLvEffectCell_ui

