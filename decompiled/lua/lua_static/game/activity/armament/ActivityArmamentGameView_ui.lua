----------------------------
-- Author: Elex
-- Date: 2018-04-23 Monday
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
local ActivityArmamentGameView_ui = class("ActivityArmamentGameView_ui")

--#ui propertys


--#function
function ActivityArmamentGameView_ui:create(owner, viewType, paramTable)
	local ret = ActivityArmamentGameView_ui.new()
	CustomUtility:LoadUi("ActivityArmamentGameView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityArmamentGameView_ui:initLang()
end

function ActivityArmamentGameView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityArmamentGameView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityArmamentGameView_ui:onTButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTButtonClick", pSender, event)
end

function ActivityArmamentGameView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function ActivityArmamentGameView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function ActivityArmamentGameView_ui:onTagButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton1Click", pSender, event)
end

function ActivityArmamentGameView_ui:onTagButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton2Click", pSender, event)
end

function ActivityArmamentGameView_ui:onTagButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton3Click", pSender, event)
end

return ActivityArmamentGameView_ui

