----------------------------
-- Author: Elex
-- Date: 2018-04-12 Thursday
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
local TreasureFamSettingView_ui = class("TreasureFamSettingView_ui")

--#ui propertys


--#function
function TreasureFamSettingView_ui:create(owner, viewType)
	local ret = TreasureFamSettingView_ui.new()
	CustomUtility:LoadUi("TreasureFamSettingView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamSettingView_ui:initLang()
	ButtonSmoker:setText(self.m_resetButton, "4512050")
	ButtonSmoker:setText(self.m_leaveButton, "4512049")
end

function TreasureFamSettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamSettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamSettingView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureFamSettingView_ui:onResetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResetButtonClick", pSender, event)
end

function TreasureFamSettingView_ui:onLeaveButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaveButtonClick", pSender, event)
end

return TreasureFamSettingView_ui

