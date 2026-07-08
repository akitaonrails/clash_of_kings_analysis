----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local HolyLandChangeCampView_ui = class("HolyLandChangeCampView_ui")

--#ui propertys


--#function
function HolyLandChangeCampView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandChangeCampView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandChangeCampView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandChangeCampView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandChangeCampView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandChangeCampView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandChangeCampView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandChangeCampView_ui:onCheckMessage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckMessage", pSender, event)
end

return HolyLandChangeCampView_ui

