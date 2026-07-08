----------------------------
-- Author: Elex
-- Date: 2024-07-17 Wednesday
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
local SBFCampTaskView_ui = class("SBFCampTaskView_ui")

--#ui propertys


--#function
function SBFCampTaskView_ui:create(owner, viewType, paramTable)
	local ret = SBFCampTaskView_ui.new()
	CustomUtility:LoadUi("SBFCampTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampTaskView_ui:initLang()
end

function SBFCampTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampTaskView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFCampTaskView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFCampTaskView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SBFCampTaskView_ui

