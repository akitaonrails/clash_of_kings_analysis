----------------------------
-- Author: Elex
-- Date: 2025-10-23 Thursday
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
local HolyLandTeamsView_ui = class("HolyLandTeamsView_ui")

--#ui propertys


--#function
function HolyLandTeamsView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandTeamsView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HolyLandTeamsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandTeamsView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
end

function HolyLandTeamsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandTeamsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandTeamsView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function HolyLandTeamsView_ui:onControlButton33(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton33", pSender, event)
end

function HolyLandTeamsView_ui:onAttackClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackClicked", pSender, event)
end

function HolyLandTeamsView_ui:onFormationClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationClicked", pSender, event)
end

function HolyLandTeamsView_ui:onAssembleClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAssembleClicked", pSender, event)
end

return HolyLandTeamsView_ui

