----------------------------
-- Author: Elex
-- Date: 2024-07-12 Friday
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
local SBFCampSelectView_ui = class("SBFCampSelectView_ui")

--#ui propertys


--#function
function SBFCampSelectView_ui:create(owner, viewType, paramTable)
	local ret = SBFCampSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampSelectView_ui:initLang()
end

function SBFCampSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampSelectView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFCampSelectView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFCampSelectView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFCampSelectView_ui:onCheckClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckClick", pSender, event)
end

function SBFCampSelectView_ui:onSignInClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSignInClick", pSender, event)
end

return SBFCampSelectView_ui

