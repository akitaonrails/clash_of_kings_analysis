----------------------------
-- Author: Elex
-- Date: 2019-11-28 Thursday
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
local FestivalActWriteLettersContactsPlayer_ui = class("FestivalActWriteLettersContactsPlayer_ui")

--#ui propertys


--#function
function FestivalActWriteLettersContactsPlayer_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersContactsPlayer_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FestivalActWriteLettersContactsPlayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersContactsPlayer_ui:initLang()
end

function FestivalActWriteLettersContactsPlayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersContactsPlayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersContactsPlayer_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function FestivalActWriteLettersContactsPlayer_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function FestivalActWriteLettersContactsPlayer_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function FestivalActWriteLettersContactsPlayer_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return FestivalActWriteLettersContactsPlayer_ui

