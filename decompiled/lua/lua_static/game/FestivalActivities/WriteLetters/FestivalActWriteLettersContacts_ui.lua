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
local FestivalActWriteLettersContacts_ui = class("FestivalActWriteLettersContacts_ui")

--#ui propertys


--#function
function FestivalActWriteLettersContacts_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersContacts_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FestivalActWriteLettersContacts.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersContacts_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "681377")
	ButtonSmoker:setText(self.m_sendBtn, "190015")
end

function FestivalActWriteLettersContacts_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersContacts_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersContacts_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

return FestivalActWriteLettersContacts_ui

