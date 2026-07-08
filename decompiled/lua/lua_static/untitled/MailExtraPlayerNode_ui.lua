----------------------------
-- Author: Elex
-- Date: 2025-11-21 Friday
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
local MailExtraPlayerNode_ui = class("MailExtraPlayerNode_ui")

--#ui propertys


--#function
function MailExtraPlayerNode_ui:create(owner, viewType, paramTable)
	local ret = MailExtraPlayerNode_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailExtraPlayerNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailExtraPlayerNode_ui:initLang()
	LabelSmoker:setText(self.m_trapLossTxt1, "105555")
	LabelSmoker:setText(self.m_killText1, "105543")
	LabelSmoker:setText(self.m_loseText1, "105544")
	LabelSmoker:setText(self.m_woundedText1, "105545")
	LabelSmoker:setText(self.m_surplusText1, "114113")
	LabelSmoker:setText(self.m_healText1, "111402")
	LabelSmoker:setText(self.m_trapLossTxt2, "105555")
	LabelSmoker:setText(self.m_killText2, "105543")
	LabelSmoker:setText(self.m_loseText2, "105544")
	LabelSmoker:setText(self.m_woundedText2, "105545")
	LabelSmoker:setText(self.m_surplusText2, "114113")
	LabelSmoker:setText(self.m_healText2, "111402")
end

function MailExtraPlayerNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailExtraPlayerNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailExtraPlayerNode_ui

