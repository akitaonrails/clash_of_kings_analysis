----------------------------
-- Author: Elex
-- Date: 2019-06-12 Wednesday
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
local FavorabilityEffectCell_ui = class("FavorabilityEffectCell_ui")

--#ui propertys


--#function
function FavorabilityEffectCell_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityEffectCell_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FavorabilityEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityEffectCell_ui:initLang()
end

function FavorabilityEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FavorabilityEffectCell_ui

