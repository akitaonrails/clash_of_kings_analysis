----------------------------
-- Author: Elex
-- Date: 2024-07-22 Monday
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
local TagSelectPopUp_ui = class("TagSelectPopUp_ui")

--#ui propertys


--#function
function TagSelectPopUp_ui:create(owner, viewType, paramTable)
	local ret = TagSelectPopUp_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("TagSelectPopUp.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TagSelectPopUp_ui:initLang()
	LabelSmoker:setText(self.m_titleLbl, "361005")
	LabelSmoker:setText(self.m_lb1, "361006")
	ButtonSmoker:setText(self.m_btnOK, "361008")
end

function TagSelectPopUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TagSelectPopUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TagSelectPopUp_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TagSelectPopUp_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TagSelectPopUp_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TagSelectPopUp_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return TagSelectPopUp_ui

