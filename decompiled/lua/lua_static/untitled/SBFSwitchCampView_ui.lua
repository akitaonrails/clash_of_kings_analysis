----------------------------
-- Author: Elex
-- Date: 2026-01-07 Wednesday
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
local SBFSwitchCampView_ui = class("SBFSwitchCampView_ui")

--#ui propertys


--#function
function SBFSwitchCampView_ui:create(owner, viewType, paramTable)
	local ret = SBFSwitchCampView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSwitchCampView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSwitchCampView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelMessageName, "149208")
end

function SBFSwitchCampView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSwitchCampView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSwitchCampView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFSwitchCampView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFSwitchCampView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFSwitchCampView_ui:onButtonMsg(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonMsg", pSender, event)
end

return SBFSwitchCampView_ui

