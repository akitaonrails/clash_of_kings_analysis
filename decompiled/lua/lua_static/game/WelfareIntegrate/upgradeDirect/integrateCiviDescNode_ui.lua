----------------------------
-- Author: Elex
-- Date: 2022-03-23 Wednesday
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
local integrateCiviDescNode_ui = class("integrateCiviDescNode_ui")

--#ui propertys


--#function
function integrateCiviDescNode_ui:create(owner, viewType, paramTable)
	local ret = integrateCiviDescNode_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("integrateUpDirectCivi.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateCiviDescNode_ui:initLang()
	LabelSmoker:setText(self.m_name5Label, "670428")
	LabelSmoker:setText(self.m_name1Label, "175674")
	LabelSmoker:setText(self.m_name2Label, "175675")
	LabelSmoker:setText(self.m_name3Label, "175676")
	LabelSmoker:setText(self.m_name4Label, "5530316")
end

function integrateCiviDescNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateCiviDescNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateCiviDescNode_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

function integrateCiviDescNode_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function integrateCiviDescNode_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function integrateCiviDescNode_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function integrateCiviDescNode_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

return integrateCiviDescNode_ui

