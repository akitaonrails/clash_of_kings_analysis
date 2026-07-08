----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local FestivalActWriteLettersContactsCell_ui = class("FestivalActWriteLettersContactsCell_ui")

--#ui propertys


--#function
function FestivalActWriteLettersContactsCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersContactsCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FestivalActWriteLettersContactsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersContactsCell_ui:initLang()
end

function FestivalActWriteLettersContactsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersContactsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersContactsCell_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

return FestivalActWriteLettersContactsCell_ui

