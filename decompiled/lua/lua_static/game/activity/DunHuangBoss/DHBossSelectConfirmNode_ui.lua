----------------------------
-- Author: Elex
-- Date: 2022-08-17 Wednesday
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
local DHBossSelectConfirmNode_ui = class("DHBossSelectConfirmNode_ui")

--#ui propertys


--#function
function DHBossSelectConfirmNode_ui:create(owner, viewType, paramTable)
	local ret = DHBossSelectConfirmNode_ui.new()
	CustomUtility:LoadUi("DHBossSelectConfirmNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossSelectConfirmNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF3, "52571030")
	LabelSmoker:setText(self.m_pLabelTTF4, "52571031")
	ButtonSmoker:setText(self.m_btnOK, "110031")
	ButtonSmoker:setText(self.m_btnCancel, "111906")
end

function DHBossSelectConfirmNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossSelectConfirmNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DHBossSelectConfirmNode_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

function DHBossSelectConfirmNode_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

return DHBossSelectConfirmNode_ui

