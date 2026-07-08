----------------------------
-- Author: Elex
-- Date: 2024-11-27 Wednesday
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
local DLSCodeChapterItem_ui = class("DLSCodeChapterItem_ui")

--#ui propertys


--#function
function DLSCodeChapterItem_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeChapterItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodeChapterItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeChapterItem_ui:initLang()
end

function DLSCodeChapterItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeChapterItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeChapterItem_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return DLSCodeChapterItem_ui

