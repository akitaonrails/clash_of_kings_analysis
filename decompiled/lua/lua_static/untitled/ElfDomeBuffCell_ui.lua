----------------------------
-- Author: Elex
-- Date: 2025-02-26 Wednesday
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
local ElfDomeBuffCell_ui = class("ElfDomeBuffCell_ui")

--#ui propertys


--#function
function ElfDomeBuffCell_ui:create(owner, viewType, paramTable)
	local ret = ElfDomeBuffCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ElfDomeBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ElfDomeBuffCell_ui:initLang()
end

function ElfDomeBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ElfDomeBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ElfDomeBuffCell_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

return ElfDomeBuffCell_ui

