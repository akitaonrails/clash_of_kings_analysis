----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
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
local TreasureFamLevelPopupView_ui = class("TreasureFamLevelPopupView_ui")

--#ui propertys


--#function
function TreasureFamLevelPopupView_ui:create(owner, viewType)
	local ret = TreasureFamLevelPopupView_ui.new()
	CustomUtility:LoadUi("TreasureFamLevelPopupView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamLevelPopupView_ui:initLang()
	LabelSmoker:setText(self.m_desLabel, "4512060")
	ButtonSmoker:setText(self.m_goButton, "9400630")
end

function TreasureFamLevelPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamLevelPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamLevelPopupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureFamLevelPopupView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

return TreasureFamLevelPopupView_ui

