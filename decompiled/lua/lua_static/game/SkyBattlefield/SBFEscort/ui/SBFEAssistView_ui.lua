----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFEAssistView_ui = class("SBFEAssistView_ui")

--#ui propertys


--#function
function SBFEAssistView_ui:create(owner, viewType, paramTable)
	local ret = SBFEAssistView_ui.new()
	CustomUtility:LoadUi("SBFEAssistView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEAssistView_ui:initLang()
	LabelSmoker:setText(self.m_titleText, "115151")
	LabelSmoker:setText(self.m_tipTxt1, "115152")
	ButtonSmoker:setText(self.m_cancelBtn, "cancel_btn_label")
	ButtonSmoker:setText(self.m_sendBtn, "115154")
end

function SBFEAssistView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEAssistView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEAssistView_ui:onCancelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClick", pSender, event)
end

function SBFEAssistView_ui:onSendClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendClick", pSender, event)
end

return SBFEAssistView_ui

