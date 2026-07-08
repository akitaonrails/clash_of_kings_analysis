----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local FestivalActWriteLettersWriteCell_ui = class("FestivalActWriteLettersWriteCell_ui")

--#ui propertys


--#function
function FestivalActWriteLettersWriteCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersWriteCell_ui.new()
	CustomUtility:LoadUi("FestivalActWriteLettersWriteCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersWriteCell_ui:initLang()
end

function FestivalActWriteLettersWriteCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersWriteCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersWriteCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return FestivalActWriteLettersWriteCell_ui

