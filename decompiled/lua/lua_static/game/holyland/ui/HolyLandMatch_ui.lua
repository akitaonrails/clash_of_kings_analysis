----------------------------
-- Author: Elex
-- Date: 2025-11-13 Thursday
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
local HolyLandMatch_ui = class("HolyLandMatch_ui")

--#ui propertys


--#function
function HolyLandMatch_ui:create(owner, viewType, paramTable)
	local ret = HolyLandMatch_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandMatch.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandMatch_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF20, "670976")
end

function HolyLandMatch_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandMatch_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandMatch_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function HolyLandMatch_ui:onClickGoTo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoTo", pSender, event)
end

function HolyLandMatch_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return HolyLandMatch_ui

