----------------------------
-- Author: Elex
-- Date: 2021-06-17 Thursday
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
local EpochProgressCell_ui = class("EpochProgressCell_ui")

--#ui propertys


--#function
function EpochProgressCell_ui:create(owner, viewType, paramTable)
	local ret = EpochProgressCell_ui.new()
	CustomUtility:LoadUi("EpochProgressCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EpochProgressCell_ui:initLang()
end

function EpochProgressCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EpochProgressCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EpochProgressCell_ui

