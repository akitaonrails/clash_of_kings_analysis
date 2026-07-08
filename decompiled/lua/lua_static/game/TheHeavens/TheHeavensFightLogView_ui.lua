----------------------------
-- Author: Elex
-- Date: 2024-05-20 Monday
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
local TheHeavensFightLogView_ui = class("TheHeavensFightLogView_ui")

--#ui propertys


--#function
function TheHeavensFightLogView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensFightLogView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensFightLogView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensFightLogView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52027196")
	LabelSmoker:setText(self.m_lbTip, "138130")
end

function TheHeavensFightLogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensFightLogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensFightLogView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TheHeavensFightLogView_ui

