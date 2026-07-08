----------------------------
-- Author: Elex
-- Date: 2025-08-27 Wednesday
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
local StrongestLordMandateView_ui = class("StrongestLordMandateView_ui")

--#ui propertys


--#function
function StrongestLordMandateView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordMandateView_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StrongestLordMandateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordMandateView_ui:initLang()
end

function StrongestLordMandateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordMandateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordMandateView_ui:onGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoClick", pSender, event)
end

function StrongestLordMandateView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return StrongestLordMandateView_ui

