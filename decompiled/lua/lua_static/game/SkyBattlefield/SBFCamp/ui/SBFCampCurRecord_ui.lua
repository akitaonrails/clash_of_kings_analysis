----------------------------
-- Author: Elex
-- Date: 2024-07-09 Tuesday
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
local SBFCampCurRecord_ui = class("SBFCampCurRecord_ui")

--#ui propertys


--#function
function SBFCampCurRecord_ui:create(owner, viewType, paramTable)
	local ret = SBFCampCurRecord_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampCurRecord.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampCurRecord_ui:initLang()
end

function SBFCampCurRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampCurRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampCurRecord_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFCampCurRecord_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFCampCurRecord_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return SBFCampCurRecord_ui

