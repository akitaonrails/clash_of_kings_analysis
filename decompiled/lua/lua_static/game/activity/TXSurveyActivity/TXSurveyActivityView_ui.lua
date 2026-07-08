----------------------------
-- Author: Elex
-- Date: 2026-06-22 Monday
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
local TXSurveyActivityView_ui = class("TXSurveyActivityView_ui")

--#ui propertys


--#function
function TXSurveyActivityView_ui:create(owner, viewType, paramTable)
	local ret = TXSurveyActivityView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TXSurveyActivtyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TXSurveyActivityView_ui:initLang()
end

function TXSurveyActivityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TXSurveyActivityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TXSurveyActivityView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

function TXSurveyActivityView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function TXSurveyActivityView_ui:onButtonNoGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonNoGo", pSender, event)
end

function TXSurveyActivityView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return TXSurveyActivityView_ui

