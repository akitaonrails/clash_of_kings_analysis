----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local SBFScienceUpLevel_ui = class("SBFScienceUpLevel_ui")

--#ui propertys


--#function
function SBFScienceUpLevel_ui:create(owner, viewType, paramTable)
	local ret = SBFScienceUpLevel_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFScienceUpLevel.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFScienceUpLevel_ui:initLang()
	LabelSmoker:setText(self.m_pLabelRank1, "52793111")
	LabelSmoker:setText(self.m_pLabelRank2, "52793112")
end

function SBFScienceUpLevel_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFScienceUpLevel_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFScienceUpLevel_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFScienceUpLevel_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFScienceUpLevel_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFScienceUpLevel_ui:onTypeBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn1Click", pSender, event)
end

function SBFScienceUpLevel_ui:onTypeBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn2Click", pSender, event)
end

return SBFScienceUpLevel_ui

