----------------------------
-- Author: Elex
-- Date: 2024-07-19 Friday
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
local SBFCampView_ui = class("SBFCampView_ui")

--#ui propertys


--#function
function SBFCampView_ui:create(owner, viewType, paramTable)
	local ret = SBFCampView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampView_ui:initLang()
end

function SBFCampView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampView_ui:onControlButton100(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton100", pSender, event)
end

function SBFCampView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFCampView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFCampView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFCampView_ui:onChangeNameClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeNameClick", pSender, event)
end

function SBFCampView_ui:onRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordClick", pSender, event)
end

return SBFCampView_ui

