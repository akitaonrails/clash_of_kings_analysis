----------------------------
-- Author: Elex
-- Date: 2025-02-10 Monday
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
local FactionDetailCellEffectViewCell_ui = class("FactionDetailCellEffectViewCell_ui")

--#ui propertys


--#function
function FactionDetailCellEffectViewCell_ui:create(owner, viewType, paramTable)
	local ret = FactionDetailCellEffectViewCell_ui.new()
	CustomUtility:LoadUi("FactionDetailCellEffectViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionDetailCellEffectViewCell_ui:initLang()
end

function FactionDetailCellEffectViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionDetailCellEffectViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionDetailCellEffectViewCell_ui

