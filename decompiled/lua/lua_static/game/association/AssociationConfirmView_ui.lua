----------------------------
-- Author: Elex
-- Date: 2020-06-29 Monday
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
local AssociationConfirmView_ui = class("AssociationConfirmView_ui")

--#ui propertys


--#function
function AssociationConfirmView_ui:create(owner, viewType, paramTable)
	local ret = AssociationConfirmView_ui.new()
	CustomUtility:LoadUi("AssociationConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AssociationConfirmView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9201336")
	LabelSmoker:setText(self.m_lblDes1, "9201356")
	LabelSmoker:setText(self.m_lblDes2, "9201357")
	LabelSmoker:setText(self.m_lblDes3, "9201354")
	ButtonSmoker:setText(self.m_btnCancel1, "132313")
	ButtonSmoker:setText(self.m_btnNext1, "9201359")
	ButtonSmoker:setText(self.m_btnCancel2, "132313")
	ButtonSmoker:setText(self.m_btnNext2, "9201359")
	ButtonSmoker:setText(self.m_btnNext3, "101274")
end

function AssociationConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AssociationConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AssociationConfirmView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AssociationConfirmView_ui:onClickCancel1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel1", pSender, event)
end

function AssociationConfirmView_ui:onClickNext1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext1", pSender, event)
end

function AssociationConfirmView_ui:onClickCancel2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel2", pSender, event)
end

function AssociationConfirmView_ui:onClickNext2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext2", pSender, event)
end

function AssociationConfirmView_ui:onClickNext3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext3", pSender, event)
end

function AssociationConfirmView_ui:onClickChooseTelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseTelBtn", pSender, event)
end

return AssociationConfirmView_ui

