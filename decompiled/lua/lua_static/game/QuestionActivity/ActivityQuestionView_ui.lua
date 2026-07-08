----------------------------
-- Author: Elex
-- Date: 2018-03-26 Monday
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
local ActivityQuestionView_ui = class("ActivityQuestionView_ui")

--#ui propertys


--#function
function ActivityQuestionView_ui:create(owner, viewType, paramTable)
	local ret = ActivityQuestionView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ActivityQuestionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityQuestionView_ui:initLang()
end

function ActivityQuestionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityQuestionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityQuestionView_ui:onKingdomClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKingdomClick", pSender, event)
end

function ActivityQuestionView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return ActivityQuestionView_ui

