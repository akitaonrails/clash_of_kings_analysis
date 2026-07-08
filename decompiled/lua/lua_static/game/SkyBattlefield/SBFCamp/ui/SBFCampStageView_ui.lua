----------------------------
-- Author: Elex
-- Date: 2024-08-07 Wednesday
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
local SBFCampStageView_ui = class("SBFCampStageView_ui")

--#ui propertys


--#function
function SBFCampStageView_ui:create(owner, viewType, paramTable)
	local ret = SBFCampStageView_ui.new()
	CustomUtility:LoadUi("SBFCampStageView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampStageView_ui:initLang()
end

function SBFCampStageView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampStageView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampStageView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFCampStageView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFCampStageView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function SBFCampStageView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

return SBFCampStageView_ui

