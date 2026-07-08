----------------------------
-- Author: Elex
-- Date: 2025-02-28 Friday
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
local ElfMoorRoundHeadCell_ui = class("ElfMoorRoundHeadCell_ui")

--#ui propertys


--#function
function ElfMoorRoundHeadCell_ui:create(owner, viewType, paramTable)
	local ret = ElfMoorRoundHeadCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ElfMoorRoundHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ElfMoorRoundHeadCell_ui:initLang()
end

function ElfMoorRoundHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ElfMoorRoundHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ElfMoorRoundHeadCell_ui

