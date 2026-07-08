----------------------------
-- Author: Elex
-- Date: 2020-02-10 Monday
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
local FTPageRename_ui = class("FTPageRename_ui")

--#ui propertys


--#function
function FTPageRename_ui:create(owner, viewType, paramTable)
	local ret = FTPageRename_ui.new()
	CustomUtility:LoadUi("FTPageRename.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTPageRename_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "9711862")
	LabelSmoker:setText(self.m_lblDesc, "9711864")
	ButtonSmoker:setText(self.m_confirmButton, "9400630")
end

function FTPageRename_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTPageRename_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTPageRename_ui:onConfirmButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmButtonClick", pSender, event)
end

return FTPageRename_ui

