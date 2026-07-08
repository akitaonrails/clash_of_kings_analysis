----------------------------
-- Author: Elex
-- Date: 2026-02-03 Tuesday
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
local TreatmentAidConfirm_ui = class("TreatmentAidConfirm_ui")

--#ui propertys


--#function
function TreatmentAidConfirm_ui:create(owner, viewType, paramTable)
	local ret = TreatmentAidConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TreatmentAidConfirm.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreatmentAidConfirm_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52661608")
	LabelSmoker:setText(self.m_lbName, "52691711")
	LabelSmoker:setText(self.m_lbKingdom, "52691711")
	LabelSmoker:setText(self.m_lbDamage, "52691711")
end

function TreatmentAidConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreatmentAidConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreatmentAidConfirm_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreatmentAidConfirm_ui:onClickSupport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSupport", pSender, event)
end

function TreatmentAidConfirm_ui:onClickSupport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSupport", pSender, event)
end

return TreatmentAidConfirm_ui

