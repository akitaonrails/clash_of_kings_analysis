----------------------------
-- Author: Elex
-- Date: 2018-05-22 Tuesday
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
local TreasureFamBuyRobTimesView_ui = class("TreasureFamBuyRobTimesView_ui")

--#ui propertys


--#function
function TreasureFamBuyRobTimesView_ui:create(owner, viewType)
	local ret = TreasureFamBuyRobTimesView_ui.new()
	CustomUtility:LoadUi("TreasureFamBuyRobTimesView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamBuyRobTimesView_ui:initLang()
	LabelSmoker:setText(self.m_titalLabel, "4512122")
	ButtonSmoker:setText(self.m_okButton, "111908")
end

function TreasureFamBuyRobTimesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamBuyRobTimesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamBuyRobTimesView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function TreasureFamBuyRobTimesView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TreasureFamBuyRobTimesView_ui

